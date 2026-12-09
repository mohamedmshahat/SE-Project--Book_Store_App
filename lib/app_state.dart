import 'package:flutter/foundation.dart';

import 'models.dart';

class AppUser {
  final String name;
  final String email;
  final String password;
  const AppUser(this.name, this.email, this.password);
}

/// In-memory state: users, cart and orders.
/// Data is lost when the app restarts. Replace the methods with real
/// backend calls (Firebase, REST API, ...) when you are ready.
class AppState extends ChangeNotifier {
  AppState() {
    // Demo account so you can log in right away.
    _users['demo@pagebound.com'] =
        const AppUser('Demo Reader', 'demo@pagebound.com', '12345678');
  }

  final Map<String, AppUser> _users = {};
  AppUser? currentUser;

  final List<CartItem> cart = [];
  double _discountRate = 0;
  int _nextOrderId = 1001;

  // ---- Auth ----
  String? register(String name, String email, String password) {
    final key = email.trim().toLowerCase();
    if (_users.containsKey(key)) return 'This email is already registered';
    final user = AppUser(name.trim(), key, password);
    _users[key] = user;
    currentUser = user;
    notifyListeners();
    return null;
  }

  String? login(String email, String password) {
    final user = _users[email.trim().toLowerCase()];
    if (user == null || user.password != password) {
      return 'Wrong email or password';
    }
    currentUser = user;
    notifyListeners();
    return null;
  }

  void logout() {
    currentUser = null;
    cart.clear();
    _discountRate = 0;
    notifyListeners();
  }

  // ---- Cart ----
  int get cartCount => cart.fold(0, (sum, i) => sum + i.quantity);

  void addToCart(Book book, BookFormat format) {
    final index =
        cart.indexWhere((c) => c.book.id == book.id && c.format == format);
    if (index >= 0) {
      cart[index].quantity++;
    } else {
      cart.add(CartItem(book: book, format: format));
    }
    notifyListeners();
  }

  void changeQuantity(CartItem item, int delta) {
    item.quantity += delta;
    if (item.quantity <= 0) cart.remove(item);
    notifyListeners();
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
  Order placeOrder(String paymentMethod) {
    final order = Order(
      id: _nextOrderId++,
      date: DateTime.now(),
      items: cart
          .map((i) =>
              CartItem(book: i.book, format: i.format, quantity: i.quantity))
          .toList(),
      subtotal: subtotal,
      discount: discount,
      shipping: shipping,
      total: total,
      paymentMethod: paymentMethod,
    );
    cart.clear();
    _discountRate = 0;
    notifyListeners();
    return order;
  }
}

final AppState appState = AppState();
