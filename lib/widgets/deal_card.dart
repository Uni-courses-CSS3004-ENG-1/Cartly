import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/product.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'pressable.dart';

/// "Deal of the day" banner with a live countdown to midnight,
/// when the next deal takes its place.
class DealCard extends StatelessWidget {
  const DealCard({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final heroTag = 'deal-product-${product.id}';
    const cream = AppColors.cream;

    return Pressable(
      onTap: () => context.push('/product/${product.id}', extra: heroTag),
      child: Container(
        constraints: const BoxConstraints(minHeight: 236),
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: context.isDark ? const Color(0xFF12493B) : AppColors.emerald,
          borderRadius: BorderRadius.circular(28),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Soft light behind the product.
            Positioned(
              right: -70,
              top: -20,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      cream.withValues(alpha: 0.22),
                      cream.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              right: 4,
              top: 18,
              bottom: 18,
              width: 168,
              child: Hero(
                tag: heroTag,
                child: CachedNetworkImage(
                  imageUrl: product.coverImage,
                  fit: BoxFit.contain,
                  errorWidget: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 168, 22),
              // Grows taller with large text instead of overflowing.
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Countdown(color: cream, accent: AppColors.peach),
                  const SizedBox(height: 18),
                  Text(
                    product.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: display(25, color: cream, height: 1.05),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: const ShapeDecoration(
                          color: AppColors.peach,
                          shape: StadiumBorder(),
                        ),
                        child: Text(
                          money(product.price),
                          style: display(19, color: AppColors.onPeach),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: ShapeDecoration(
                          shape: StadiumBorder(
                            side: BorderSide(
                              color: cream.withValues(alpha: 0.6),
                              width: 1.5,
                            ),
                          ),
                        ),
                        child: Text(
                          '-${product.discount}%',
                          style: const TextStyle(
                            color: cream,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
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

/// "DEAL OF THE DAY · 03:12:44"
class _Countdown extends StatefulWidget {
  const _Countdown({required this.color, required this.accent});

  final Color color;
  final Color accent;

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get _left {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final d = midnight.difference(now);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: ShapeDecoration(
            color: widget.accent,
            shape: const StadiumBorder(),
          ),
          child: const Text(
            'Deal of the day',
            style: TextStyle(
              color: AppColors.onPeach,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.timer_outlined,
              size: 15,
              color: widget.color.withValues(alpha: 0.7),
            ),
            const SizedBox(width: 3),
            Text(
              _left,
              style: TextStyle(
                color: widget.color.withValues(alpha: 0.7),
                fontSize: 12,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
