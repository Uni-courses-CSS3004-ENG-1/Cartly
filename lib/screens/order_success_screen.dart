import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/orders_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final order = context.watch<OrdersProvider>().byId(orderId);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              // The box pops in once: a small "delight" moment.
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.85, end: 1),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutBack,
                builder: (context, scale, child) => Transform.scale(
                  scale: scale,
                  child: Opacity(opacity: scale.clamp(0, 1), child: child),
                ),
                child: SizedBox(
                  width: 220,
                  height: 220,
                  child: Stack(
                    children: [
                      Image.asset('assets/images/brand/mark.png'),
                      Positioned(
                        right: 6,
                        top: 10,
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: context.palette.brand,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: context.palette.canvas,
                              width: 5,
                            ),
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 40,
                            color: context.palette.onBrand,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Order placed',
                style: textTheme.displaySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              if (order != null)
                Text(
                  'Order ${order.id} · ${money(order.total)}\n'
                  'Arrives ${order.delivery}',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(
                    color: context.palette.muted,
                  ),
                ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('viewReceipt'),
                  onPressed: () => context.push('/receipt/$orderId'),
                  icon: const Icon(Icons.receipt_long_rounded),
                  label: const Text('View receipt'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => context.go('/'),
                  child: const Text('Keep shopping'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
