import 'package:flutter/material.dart';

enum BookFormat { paperback, ebook, audio }

extension BookFormatX on BookFormat {
  String get label => switch (this) {
        BookFormat.paperback => 'Paperback',
        BookFormat.ebook => 'E-book',
        BookFormat.audio => 'Audio',
      };
}

class Book {
  final String id;
  final String title;
  final String author;
  final String category;
  final String description;
  final Color color;
  final Color textColor;
  final Map<BookFormat, double> prices;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    required this.color,
    required this.prices,
    this.textColor = Colors.white,
  });
}

class CartItem {
  final Book book;
  final BookFormat format;
  int quantity;

  CartItem({required this.book, required this.format, this.quantity = 1});

  double get unitPrice => book.prices[format]!;
  double get total => unitPrice * quantity;
}

class Order {
  final int id;
  final DateTime date;
  final List<CartItem> items;
  final double subtotal;
  final double discount;
  final double shipping;
  final double total;
  final String paymentMethod;

  const Order({
    required this.id,
    required this.date,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.total,
    required this.paymentMethod,
  });
}
