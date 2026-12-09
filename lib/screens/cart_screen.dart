import 'package:flutter/material.dart';

import '../app_state.dart';
import '../app_theme.dart';
import '../models.dart';
import '../widgets.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _promo = TextEditingController();

  @override
  void dispose() {
    _promo.dispose();
    super.dispose();
  }

  void _applyPromo() {
    final ok = appState.applyPromo(_promo.text);
    showMessage(context, ok ? 'Promo applied: 10% off' : 'Invalid promo code');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final items = appState.cart;
        return Scaffold(
          appBar: AppBar(title: Text('Your cart (${appState.cartCount})')),
          body: items.isEmpty
              ? Center(
                  child: Text('Your cart is empty',
                      style: Theme.of(context).textTheme.bodyMedium),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    for (final item in items) _CartTile(item: item),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _promo,
                            decoration:
                                const InputDecoration(hintText: 'Promo code'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _applyPromo,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFEFE9DC),
                            foregroundColor: AppTheme.textColor,
                            minimumSize: const Size(0, 52),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Apply'),
                        ),
                      ],
                    ),
                  ],
                ),
          bottomNavigationBar: items.isEmpty
              ? null
              : BottomBar(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SummaryRow('Subtotal', money(appState.subtotal)),
                      if (appState.discount > 0)
                        SummaryRow('Discount', '-${money(appState.discount)}'),
                      SummaryRow('Shipping', money(appState.shipping)),
                      SummaryRow('Total', money(appState.total), bold: true),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/billing'),
                        child: const Text('Checkout'),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class _CartTile extends StatelessWidget {
  final CartItem item;
  const _CartTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        children: [
          BookCover(book: item.book, width: 64, height: 92, fontSize: 11),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.book.title,
                    style: textTheme.bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w600)),
                Text(item.format.label, style: textTheme.bodyMedium),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Decrease quantity',
                          onPressed: () => appState.changeQuantity(item, -1),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text('${item.quantity}'),
                        IconButton(
                          tooltip: 'Increase quantity',
                          onPressed: () => appState.changeQuantity(item, 1),
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                    Text(money(item.total),
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
