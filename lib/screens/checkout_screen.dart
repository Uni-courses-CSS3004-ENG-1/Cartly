import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/account_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/orders_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/icon_tile.dart';
import '../widgets/labeled_field.dart';

enum Delivery {
  standard(
    'Standard',
    'Free · arrives in 3–5 days',
    0,
    4,
    Icons.local_shipping_rounded,
  ),
  express('Express', r'$9.99 · arrives tomorrow', 9.99, 1, Icons.bolt_rounded);

  const Delivery(this.title, this.subtitle, this.fee, this.days, this.icon);
  final IconData icon;
  final String title;
  final String subtitle;
  final double fee;
  final int days;
}

/// Demo checkout: address, delivery speed and a "Place order" button.
/// No real payment is taken.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: context.read<AccountProvider>().isSignedIn
        ? context.read<AccountProvider>().name
        : '',
  );
  final _address = TextEditingController();
  final _city = TextEditingController(text: 'Almaty');
  Delivery _delivery = Delivery.standard;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _city.dispose();
    super.dispose();
  }

  void _placeOrder() {
    if (!_form.currentState!.validate()) return;

    final cart = context.read<CartProvider>();
    context.read<OrdersProvider>().place(
      items: cart.items,
      total: cart.subtotal + _delivery.fee,
      address: '${_address.text.trim()}, ${_city.text.trim()}',
      delivery: deliveryDate(_delivery.days),
    );
    cart.clear();
    // Replace checkout: Back must not return to an already paid cart.
    context.pushReplacement('/order-success');
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final textTheme = Theme.of(context).textTheme;
    final total = cart.subtotal + _delivery.fee;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text('Delivery address', style: textTheme.titleLarge),
            const SizedBox(height: 12),
            LabeledField(
              key: const Key('nameField'),
              label: 'Full name',
              hint: 'Abror Imamsidikov',
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              validator: _required,
            ),
            const SizedBox(height: 14),
            LabeledField(
              key: const Key('addressField'),
              label: 'Street and house',
              hint: 'Abay Ave 10, apt 5',
              controller: _address,
              textInputAction: TextInputAction.next,
              validator: _required,
            ),
            const SizedBox(height: 14),
            LabeledField(
              label: 'City',
              controller: _city,
              validator: _required,
            ),
            const SizedBox(height: 28),
            Text('Delivery', style: textTheme.titleLarge),
            const SizedBox(height: 12),
            RadioGroup<Delivery>(
              groupValue: _delivery,
              onChanged: (value) => setState(() => _delivery = value!),
              child: Column(
                children: [
                  for (final option in Delivery.values)
                    _OptionCard(
                      value: option,
                      selected: option == _delivery,
                      title: option.title,
                      subtitle: option.subtitle,
                      onTap: () => setState(() => _delivery = option),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text('Summary', style: textTheme.titleLarge),
            const SizedBox(height: 12),
            _line('Items (${cart.count})', money(cart.subtotal)),
            _line(
              'Delivery',
              _delivery.fee == 0 ? 'Free' : money(_delivery.fee),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(),
            ),
            _line('Total', money(total), bold: true),
            const SizedBox(height: 12),
            Text(
              'Demo store: no payment is taken.',
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: FilledButton(
            key: const Key('placeOrder'),
            onPressed: cart.isEmpty ? null : _placeOrder,
            child: Text('Place order · ${money(total)}'),
          ),
        ),
      ),
    );
  }

  Widget _line(String label, String value, {bool bold = false}) {
    final palette = context.palette;
    final style = TextStyle(
      fontSize: bold ? 17 : 15,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      color: bold ? palette.text : palette.muted,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.value,
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Delivery value;
  final bool selected;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(4, 6, 16, 6),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(Radii.tile),
          border: Border.all(
            color: selected ? palette.text : palette.line,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Radio<Delivery>(value: value),
            IconTile(
              icon: value.icon,
              tint: value == Delivery.standard ? Tints.sage : Tints.peach,
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  Text(
                    subtitle,
                    style: TextStyle(color: palette.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
