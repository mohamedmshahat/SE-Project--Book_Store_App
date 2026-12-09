import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'screens/billing_screen.dart';
import 'screens/book_detail_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/receipt_screen.dart';
import 'screens/register_screen.dart';

void main() => runApp(const BookStoreApp());

class BookStoreApp extends StatelessWidget {
  const BookStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pagebound',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/home': (_) => const HomeScreen(),
        '/book': (_) => const BookDetailScreen(),
        '/cart': (_) => const CartScreen(),
        '/billing': (_) => const BillingScreen(),
        '/receipt': (_) => const ReceiptScreen(),
      },
    );
  }
}
