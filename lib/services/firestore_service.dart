import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../data.dart';
import '../models.dart';

/// All Cloud Firestore reads and writes live here.
///
/// Data layout:
///   books/{bookId}                    catalog (read: signed-in, write: admin)
///   users/{uid}                       profile
///   users/{uid}/cart/{bookId_format}  saved cart
///   users/{uid}/orders/{orderId}      receipts (immutable)
///   admins/{uid}                      marks an admin account
class FirestoreService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  // ---------- Books ----------
  Stream<List<Book>> watchBooks() => _db
      .collection('books')
      .orderBy('title')
      .snapshots()
      .map((s) => s.docs.map((d) => Book.fromMap(d.id, d.data())).toList());

  /// Writes the sample catalog. Only works for admin accounts (see rules).
  Future<void> seedSampleBooks() async {
    final batch = _db.batch();
    for (final b in sampleBooks) {
      batch.set(_db.collection('books').doc(b.id), b.toMap());
    }
    await batch.commit();
  }

  // ---------- Profile ----------
  Future<void> saveProfile(String uid, String name, String email) =>
      _db.collection('users').doc(uid).set({
        'name': name,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  Future<String?> getUserName(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data()?['name'] as String?;
  }

  // ---------- Cart ----------
  CollectionReference<Map<String, dynamic>> _cart(String uid) =>
      _db.collection('users').doc(uid).collection('cart');

  Future<List<CartItem>> loadCart(String uid) async {
    final snap = await _cart(uid).get();
    return snap.docs.map((d) => CartItem.fromMap(d.data())).toList();
  }

  Future<void> saveCartItem(String uid, CartItem item) =>
      _cart(uid).doc(item.docId).set(item.toMap());

  Future<void> deleteCartItem(String uid, CartItem item) =>
      _cart(uid).doc(item.docId).delete();

  // ---------- Orders ----------
  /// Saves the receipt and empties the saved cart in ONE atomic batch.
  Future<Order> placeOrder({
    required String uid,
    required List<CartItem> items,
    required double subtotal,
    required double discount,
    required double shipping,
    required double total,
    required String paymentMethod,
    required Map<String, String> delivery,
  }) async {
    final ref = _db.collection('users').doc(uid).collection('orders').doc();
    final order = Order(
      id: ref.id,
      date: DateTime.now(),
      lines: items.map(OrderLine.fromCartItem).toList(),
      subtotal: subtotal,
      discount: discount,
      shipping: shipping,
      total: total,
      paymentMethod: paymentMethod,
    );

    final batch = _db.batch();
    batch.set(ref, {
      ...order.toMap(),
      'delivery': delivery,
      'status': 'placed',
      'createdAt': FieldValue.serverTimestamp(),
    });
    for (final i in items) {
      batch.delete(_cart(uid).doc(i.docId));
    }
    await batch.commit();
    return order;
  }

  Stream<List<Order>> watchOrders(String uid) => _db
      .collection('users')
      .doc(uid)
      .collection('orders')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) {
            final data = d.data();
            final ts = data['createdAt'] as Timestamp?;
            return Order.fromMap(d.id, data, date: ts?.toDate());
          }).toList());
}
