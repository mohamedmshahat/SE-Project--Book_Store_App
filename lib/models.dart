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

  factory Book.fromMap(String id, Map<String, dynamic> m) {
    final raw = Map<String, dynamic>.from((m['prices'] as Map?) ?? {});
    return Book(
      id: id,
      title: m['title'] as String? ?? '',
      author: m['author'] as String? ?? '',
      category: m['category'] as String? ?? '',
      description: m['description'] as String? ?? '',
      color: Color((m['color'] as num?)?.toInt() ?? 0xFF0F5C5A),
      textColor: Color((m['textColor'] as num?)?.toInt() ?? 0xFFFFFFFF),
      prices: {
        for (final f in BookFormat.values)
          if (raw[f.name] != null) f: (raw[f.name] as num).toDouble(),
      },
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'author': author,
        'category': category,
        'description': description,
        'color': color.toARGB32(),
        'textColor': textColor.toARGB32(),
        'prices': {for (final e in prices.entries) e.key.name: e.value},
      };
}

class CartItem {
  final Book book;
  final BookFormat format;
  int quantity;

  CartItem({required this.book, required this.format, this.quantity = 1});

  double get unitPrice => book.prices[format]!;
  double get total => unitPrice * quantity;
  String get docId => '${book.id}_${format.name}';

  Map<String, dynamic> toMap() => {
        'bookId': book.id,
        'format': format.name,
        'quantity': quantity,
        'book': book.toMap(),
      };

  factory CartItem.fromMap(Map<String, dynamic> m) => CartItem(
        book: Book.fromMap(
          m['bookId'] as String,
          Map<String, dynamic>.from(m['book'] as Map),
        ),
        format: BookFormat.values.byName(m['format'] as String),
        quantity: (m['quantity'] as num).toInt(),
      );
}

/// One line of a saved order (a snapshot, so old receipts never change).
class OrderLine {
  final String title;
  final String format;
  final int quantity;
  final double unitPrice;

  const OrderLine({
    required this.title,
    required this.format,
    required this.quantity,
    required this.unitPrice,
  });

  double get total => unitPrice * quantity;

  factory OrderLine.fromCartItem(CartItem i) => OrderLine(
        title: i.book.title,
        format: i.format.label,
        quantity: i.quantity,
        unitPrice: i.unitPrice,
      );

  factory OrderLine.fromMap(Map<String, dynamic> m) => OrderLine(
        title: m['title'] as String? ?? '',
        format: m['format'] as String? ?? '',
        quantity: (m['quantity'] as num?)?.toInt() ?? 1,
        unitPrice: (m['unitPrice'] as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'format': format,
        'quantity': quantity,
        'unitPrice': unitPrice,
      };
}

class Order {
  final String id;
  final DateTime date;
  final List<OrderLine> lines;
  final double subtotal;
  final double discount;
  final double shipping;
  final double total;
  final String paymentMethod;

  const Order({
    required this.id,
    required this.date,
    required this.lines,
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.total,
    required this.paymentMethod,
  });

  /// Short, human-friendly order number.
  String get number =>
      (id.length >= 6 ? id.substring(0, 6) : id).toUpperCase();

  factory Order.fromMap(String id, Map<String, dynamic> m, {DateTime? date}) =>
      Order(
        id: id,
        date: date ?? DateTime.now(),
        lines: ((m['lines'] as List?) ?? [])
            .map((l) => OrderLine.fromMap(Map<String, dynamic>.from(l as Map)))
            .toList(),
        subtotal: (m['subtotal'] as num?)?.toDouble() ?? 0,
        discount: (m['discount'] as num?)?.toDouble() ?? 0,
        shipping: (m['shipping'] as num?)?.toDouble() ?? 0,
        total: (m['total'] as num?)?.toDouble() ?? 0,
        paymentMethod: m['paymentMethod'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'lines': lines.map((l) => l.toMap()).toList(),
        'subtotal': subtotal,
        'discount': discount,
        'shipping': shipping,
        'total': total,
        'paymentMethod': paymentMethod,
      };
}
