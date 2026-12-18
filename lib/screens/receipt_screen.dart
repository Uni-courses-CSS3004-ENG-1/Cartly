import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart' show LatLng;
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/orders_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/cartly_logo.dart';
import '../widgets/delivery_map.dart';
import '../widgets/state_views.dart';

/// The receipt for one order: items, totals, payment and delivery map.
class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final order = context.watch<OrdersProvider>().byId(orderId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt'),
        actions: [
          if (order != null)
            IconButton(
              tooltip: 'Copy receipt',
              icon: const Icon(Icons.copy_rounded),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _asText(order)));
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Receipt copied')));
              },
            ),
        ],
      ),
      body: order == null
          ? const MessageView(
              icon: Icons.receipt_long_rounded,
              title: 'Receipt not found',
              message: 'This order is not on this phone.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                _Paper(order: order),
                if (order.hasLocation) ...[
                  const SizedBox(height: 20),
                  Text(
                    'Delivery location',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  DeliveryMap(
                    point: LatLng(order.latitude!, order.longitude!),
                    height: 170,
                  ),
                ],
              ],
            ),
    );
  }

  /// Plain-text copy of the receipt, e.g. to paste into a chat.
  String _asText(Order order) {
    final lines = [
      'Cartly receipt · ${order.id}',
      _dateTime(order.date),
      '',
      for (final item in order.items)
        '${item.quantity} × ${item.product.title}  ${money(item.total)}',
      '',
      'Subtotal  ${money(order.subtotal)}',
      'Delivery (${order.deliveryName})  '
          '${order.deliveryFee == 0 ? 'Free' : money(order.deliveryFee)}',
      if (order.discount > 0)
        'Promo ${order.promoCode ?? ''}  -${money(order.discount)}',
      'Total  ${money(order.total)}',
      '',
      'Deliver to: ${order.address}',
      'Arrives: ${order.delivery}',
    ];
    return lines.join('\n');
  }
}

String _dateTime(DateTime date) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${shortDate(date)}, ${date.year} · ${two(date.hour)}:${two(date.minute)}';
}

/// White "paper" with a torn zig-zag bottom edge.
class _Paper extends StatelessWidget {
  const _Paper({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    Widget line(String label, String value, {bool bold = false}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: bold ? palette.title : palette.muted,
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                  fontSize: bold ? 17 : 15,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: bold
                    ? display(20, color: palette.brand)
                    : TextStyle(color: palette.text, fontSize: 15),
              ),
            ),
          ],
        ),
      );
    }

    return ClipPath(
      clipper: _ZigZagBottom(),
      child: Container(
        color: palette.surface,
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  const CartlyLogo(height: 30),
                  const SizedBox(height: 10),
                  Text('Thank you!', style: textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(
                    'Order ${order.id} · ${_dateTime(order.date)}',
                    style: textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const _Dashed(),
            const SizedBox(height: 12),
            for (final item in order.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 34,
                      child: Text(
                        '${item.quantity}×',
                        style: TextStyle(
                          color: palette.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        item.product.title,
                        style: textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      money(item.total),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            const _Dashed(),
            const SizedBox(height: 12),
            line('Subtotal', money(order.subtotal)),
            line(
              'Delivery · ${order.deliveryName}',
              order.deliveryFee == 0 ? 'Free' : money(order.deliveryFee),
            ),
            if (order.discount > 0)
              line(
                'Promo ${order.promoCode ?? ''}',
                '-${money(order.discount)}',
              ),
            line('Payment', 'Demo (not charged)'),
            const SizedBox(height: 6),
            line('Total', money(order.total), bold: true),
            const SizedBox(height: 12),
            const _Dashed(),
            const SizedBox(height: 14),
            _Info(
              icon: Icons.location_on_outlined,
              title: 'Deliver to',
              value: order.address,
            ),
            const SizedBox(height: 10),
            _Info(
              icon: Icons.local_shipping_outlined,
              title: 'Arrives',
              value: order.delivery,
            ),
          ],
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.title, required this.value});

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: palette.brand),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.bodySmall),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}

/// - - - - - - - - line between receipt sections.
class _Dashed extends StatelessWidget {
  const _Dashed();

  @override
  Widget build(BuildContext context) {
    final color = context.palette.line;
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxWidth / 10).floor();
        return Row(
          children: [
            for (var i = 0; i < count; i++)
              Container(
                width: 5,
                height: 1.5,
                margin: const EdgeInsets.only(right: 5),
                color: color,
              ),
          ],
        );
      },
    );
  }
}

/// Rounded top, torn paper bottom.
class _ZigZagBottom extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const tooth = 12.0;
    const radius = Radii.card;
    final path = Path()
      ..moveTo(0, radius)
      ..quadraticBezierTo(0, 0, radius, 0)
      ..lineTo(size.width - radius, 0)
      ..quadraticBezierTo(size.width, 0, size.width, radius)
      ..lineTo(size.width, size.height - tooth);

    var x = size.width;
    var down = true;
    while (x > 0) {
      x -= tooth;
      path.lineTo(
        x.clamp(0, size.width),
        down ? size.height : size.height - tooth,
      );
      down = !down;
    }
    return path..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
