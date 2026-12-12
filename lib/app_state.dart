import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'models.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';

/// App-wide state backed by Firebase Auth + Cloud Firestore.
/// Call [init] once, after Firebase.initializeApp().
class AppState extends ChangeNotifier {
  final AuthService _auth = AuthService();
  final FirestoreService db = FirestoreService();

  String userName = '';
  final List<CartItem> cart = [];
  double _discountRate = 0;
  StreamSubscription<User?>? _authSub;

  String? get uid => _auth.currentUser?.uid;

  void init() {
    _authSub ??= _auth.authChanges.listen(_onAuthChanged);
  }

  Future<void> _onAuthChanged(User? user) async {
    cart.clear();
    _discountRate = 0;
    if (user == null) {
      userName = '';
      notifyListeners();
      return;
    }
    userName = user.displayName ?? '';
    notifyListeners();
    try {
      final name = await db.getUserName(user.uid);
      if (name != null && name.isNotEmpty) userName = name;
      final saved = await db.loadCart(user.uid);
      if (_auth.currentUser?.uid == user.uid && cart.isEmpty) {
        cart.addAll(saved);
      }
    } catch (e) {
      debugPrint('Could not load profile/cart: $e');
    }
    notifyListeners();
  }

  // ---- Auth (each returns an error message, or null on success) ----
  Future<String?> register(String name, String email, String password) async {
    try {
      final user = await _auth.register(name, email, password);
      userName = name.trim();
      try {
        await db.saveProfile(user.uid, userName, email.trim());
      } catch (e) {
        debugPrint('Could not save profile: $e');
      }
      notifyListeners();
      return null;
    } catch (e) {
      return authErrorMessage(e);
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      await _auth.login(email, password);
      return null;
    } catch (e) {
      return authErrorMessage(e);
    }
  }

  Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordReset(email);
      return null;
    } catch (e) {
      return authErrorMessage(e);
    }
  }

  Future<void> logout() => _auth.logout();

  // ---- Catalog and orders ----
  Stream<List<Book>> watchBooks() => db.watchBooks();

  Stream<List<Order>> watchOrders() {
    final id = uid;
    if (id == null) return const Stream.empty();
    return db.watchOrders(id);
  }

  // ---- Cart (kept in memory and saved to Firestore) ----
  int get cartCount => cart.fold(0, (sum, i) => sum + i.quantity);

  void addToCart(Book book, BookFormat format) {
    final index =
        cart.indexWhere((c) => c.book.id == book.id && c.format == format);
    final CartItem item;
    if (index >= 0) {
      item = cart[index];
      item.quantity++;
    } else {
      item = CartItem(book: book, format: format);
      cart.add(item);
    }
    notifyListeners();
    _syncItem(item);
  }

  void changeQuantity(CartItem item, int delta) {
    item.quantity += delta;
    if (item.quantity <= 0) cart.remove(item);
    notifyListeners();
    _syncItem(item);
  }

  Future<void> _syncItem(CartItem item) async {
    final id = uid;
    if (id == null) return;
    try {
      if (item.quantity <= 0) {
        await db.deleteCartItem(id, item);
      } else {
        await db.saveCartItem(id, item);
      }
    } catch (e) {
      debugPrint('Cart sync failed: $e');
    }
  }

  /// Demo promo code: BOOK10 = 10% off.
  bool applyPromo(String code) {
    if (code.trim().toUpperCase() == 'BOOK10') {
      _discountRate = 0.10;
      notifyListeners();
      return true;
    }
    return false;
  }

  double get subtotal => cart.fold(0.0, (sum, i) => sum + i.total);
  double get discount => subtotal * _discountRate;
  double get shipping => cart.isEmpty ? 0 : 3.0;
  double get total => subtotal - discount + shipping;

  // ---- Billing ----
  Future<Order> placeOrder(
    String paymentMethod,
    Map<String, String> delivery,
  ) async {
    final id = uid;
    if (id == null) throw StateError('Not signed in');
    final order = await db
        .placeOrder(
          uid: id,
          items: List.of(cart),
          subtotal: subtotal,
          discount: discount,
          shipping: shipping,
          total: total,
          paymentMethod: paymentMethod,
          delivery: delivery,
        )
        .timeout(const Duration(seconds: 20));
    cart.clear();
    _discountRate = 0;
    notifyListeners();
    return order;
  }
}

final AppState appState = AppState();
