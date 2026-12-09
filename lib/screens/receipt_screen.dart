import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../app_theme.dart';
import '../models.dart';
import '../widgets.dart';

class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({super.key});

  Future<void> _downloadPdf(Order order) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Pagebound - Receipt',
                style:
                    pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 12),
            pw.Text('Order #${order.id}'),
            pw.Text('Date: ${formatDate(order.date)}'),
            pw.Text('Paid with: ${order.paymentMethod}'),
            pw.Divider(),
            for (final i in order.items)
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                          '${i.book.title} (${i.format.label}) x ${i.quantity}'),
                    ),
                    pw.Text(money(i.total)),
                  ],
                ),
              ),
            pw.Divider(),
            _pdfRow('Subtotal', money(order.subtotal)),
            if (order.discount > 0)
              _pdfRow('Discount', '-${money(order.discount)}'),
            _pdfRow('Shipping', money(order.shipping)),
            _pdfRow('Total', money(order.total), bold: true),
          ],
        ),
      ),
    );
    await Printing.layoutPdf(
      onLayout: (_) async => doc.save(),
      name: 'receipt-${order.id}.pdf',
    );
  }

  pw.Widget _pdfRow(String label, String value, {bool bold = false}) {
    final style = pw.TextStyle(
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal);
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [pw.Text(label, style: style), pw.Text(value, style: style)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = ModalRoute.of(context)!.settings.arguments as Order;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                    color: AppTheme.primaryColor, shape: BoxShape.circle),
                child: const Icon(Icons.check, color: Colors.white, size: 36),
              ),
              const SizedBox(height: 16),
              Text('Payment successful', style: textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text('Your receipt is ready.', style: textTheme.bodyMedium),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Column(
                  children: [
                    _row('Order', '#${order.id}', strong: true),
                    _row('Date', formatDate(order.date)),
                    _row('Paid with', order.paymentMethod),
                    const Divider(height: 28),
                    for (final i in order.items)
                      _row('${i.book.title} × ${i.quantity}', money(i.total),
                          strong: true),
                    const Divider(height: 28),
                    SummaryRow('Subtotal', money(order.subtotal)),
                    if (order.discount > 0)
                      SummaryRow('Discount', '-${money(order.discount)}'),
                    SummaryRow('Shipping', money(order.shipping)),
                    SummaryRow('Total', money(order.total), bold: true),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => _downloadPdf(order),
                child: const Text('Download receipt (PDF)'),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context, '/home', (_) => false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEFE9DC),
                  foregroundColor: AppTheme.textColor,
                ),
                child: const Text('Back to home'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool strong = false}) {
    final style = TextStyle(
      fontSize: 14,
      fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
      color: strong ? AppTheme.textColor : AppTheme.secondaryColor,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
