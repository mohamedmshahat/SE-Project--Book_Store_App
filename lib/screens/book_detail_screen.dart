import 'package:flutter/material.dart';

import '../app_state.dart';
import '../app_theme.dart';
import '../models.dart';
import '../widgets.dart';

class BookDetailScreen extends StatefulWidget {
  const BookDetailScreen({super.key});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  BookFormat _format = BookFormat.paperback;

  @override
  Widget build(BuildContext context) {
    final book = ModalRoute.of(context)!.settings.arguments as Book;
    final textTheme = Theme.of(context).textTheme;
    final price = book.prices[_format]!;

    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          children: [
            Center(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x2E000000),
                        blurRadius: 24,
                        offset: Offset(0, 12)),
                  ],
                ),
                child: BookCover(
                    book: book, width: 150, height: 216, fontSize: 20),
              ),
            ),
            const SizedBox(height: 22),
            Text(book.title,
                textAlign: TextAlign.center, style: textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text('by ${book.author}', style: textTheme.bodyMedium),
            const SizedBox(height: 20),
            Row(
              children: [
                for (final f in BookFormat.values) ...[
                  Expanded(
                    child: _FormatButton(
                      label: f.label,
                      price: money(book.prices[f]!),
                      selected: f == _format,
                      onTap: () => setState(() => _format = f),
                    ),
                  ),
                  if (f != BookFormat.values.last) const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 22),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('About this book', style: textTheme.titleLarge),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(book.description,
                  style: textTheme.bodyLarge?.copyWith(height: 1.5)),
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(book.category, style: textTheme.bodyMedium),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomBar(
        child: ElevatedButton(
          onPressed: () {
            appState.addToCart(book, _format);
            showMessage(
              context,
              'Added to cart',
              action: SnackBarAction(
                label: 'View cart',
                onPressed: () => Navigator.pushNamed(context, '/cart'),
              ),
            );
          },
          child: Text('Add to cart · ${money(price)}'),
        ),
      ),
    );
  }
}

class _FormatButton extends StatelessWidget {
  final String label;
  final String price;
  final bool selected;
  final VoidCallback onTap;

  const _FormatButton({
    required this.label,
    required this.price,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppTheme.primaryColor : AppTheme.borderColor,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(label,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(price, style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
