import 'package:flutter/material.dart';

import '../app_state.dart';
import '../app_theme.dart';
import '../widgets.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _phone = TextEditingController();
  final _card = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();
  bool _payByCard = true;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _name.text = appState.userName;
  }

  @override
  void dispose() {
    for (final c in [_name, _address, _city, _phone, _card, _expiry, _cvv]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v, String message) =>
      (v == null || v.trim().isEmpty) ? message : null;

  Future<void> _pay() async {
    if (!_formKey.currentState!.validate() || _loading) return;
    setState(() => _loading = true);
    try {
      // Card details are only validated here, never stored.
      final order = await appState.placeOrder(
        _payByCard ? 'Card' : 'Cash on delivery',
        {
          'name': _name.text.trim(),
          'address': _address.text.trim(),
          'city': _city.text.trim(),
          'phone': _phone.text.trim(),
        },
      );
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/receipt',
        (route) => route.isFirst,
        arguments: order,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      showMessage(context,
          'Could not place the order. Check your connection and try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Billing')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Delivery address', style: textTheme.titleLarge),
              const SizedBox(height: 12),
              LabeledField(
                label: 'Full name',
                hint: 'Your name',
                controller: _name,
                action: TextInputAction.next,
                validator: (v) => _required(v, 'Please enter your name'),
              ),
              const SizedBox(height: 12),
              LabeledField(
                label: 'Address',
                hint: 'Street and building',
                controller: _address,
                action: TextInputAction.next,
                validator: (v) => _required(v, 'Please enter your address'),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: LabeledField(
                      label: 'City',
                      hint: 'City',
                      controller: _city,
                      action: TextInputAction.next,
                      validator: (v) => _required(v, 'Required'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: LabeledField(
                      label: 'Phone',
                      hint: 'Phone',
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      action: TextInputAction.next,
                      validator: (v) {
                        final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                        return digits.length < 8 ? 'Invalid phone' : null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text('Payment', style: textTheme.titleLarge),
              const SizedBox(height: 12),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: true, label: Text('Card')),
                  ButtonSegment(value: false, label: Text('Cash on delivery')),
                ],
                selected: {_payByCard},
                onSelectionChanged: (s) =>
                    setState(() => _payByCard = s.first),
              ),
              if (_payByCard) ...[
                const SizedBox(height: 12),
                LabeledField(
                  label: 'Card number',
                  hint: 'Card number',
                  controller: _card,
                  keyboardType: TextInputType.number,
                  action: TextInputAction.next,
                  validator: (v) {
                    final digits = (v ?? '').replaceAll(RegExp(r'\s'), '');
                    return RegExp(r'^\d{12,19}$').hasMatch(digits)
                        ? null
                        : 'Enter a valid card number';
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: LabeledField(
                        label: 'Expiry',
                        hint: 'MM / YY',
                        controller: _expiry,
                        keyboardType: TextInputType.datetime,
                        action: TextInputAction.next,
                        validator: (v) => RegExp(
                                    r'^(0[1-9]|1[0-2])\s?/\s?\d{2}$')
                                .hasMatch((v ?? '').trim())
                            ? null
                            : 'Use MM / YY',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: LabeledField(
                        label: 'CVV',
                        hint: 'CVV',
                        controller: _cvv,
                        keyboardType: TextInputType.number,
                        obscure: true,
                        action: TextInputAction.done,
                        validator: (v) =>
                            RegExp(r'^\d{3,4}$').hasMatch((v ?? '').trim())
                                ? null
                                : 'Invalid CVV',
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SummaryRow('Total (${appState.cartCount} items)',
                money(appState.total),
                bold: true),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _loading ? null : _pay,
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor),
              child: _loading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Text(_payByCard
                      ? 'Pay ${money(appState.total)}'
                      : 'Place order · ${money(appState.total)}'),
            ),
          ],
        ),
      ),
    );
  }
}
