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
        constraints: const BoxConstraints(minHeight: 200),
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
              right: 8,
              top: 16,
              bottom: 16,
              width: 150,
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
              padding: const EdgeInsets.fromLTRB(20, 20, 158, 18),
              // Grows taller with large text instead of overflowing.
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      const _Pill(
                        text: 'Deal of the day',
                        color: AppColors.onPeach,
                        fill: AppColors.peach,
                      ),
                      _Pill(
                        text: '-${product.discount}%',
                        color: cream,
                        border: cream.withValues(alpha: 0.6),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: display(24, color: cream, height: 1.05),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    children: [
                      Text(
                        money(product.price),
                        style: display(26, color: AppColors.peach),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          money(product.oldPrice),
                          style: TextStyle(
                            color: cream.withValues(alpha: 0.6),
                            fontSize: 14,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: cream.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const _Countdown(color: cream),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small rounded label used on the deal card.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.text,
    required this.color,
    this.fill,
    this.border,
  });

  final String text;
  final Color color;
  final Color? fill;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: ShapeDecoration(
        color: fill,
        shape: StadiumBorder(
          side: border == null
              ? BorderSide.none
              : BorderSide(color: border!, width: 1.2),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// "Ends in 03:12:44", counting down to midnight.
class _Countdown extends StatefulWidget {
  const _Countdown({required this.color});

  final Color color;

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
    final color = widget.color.withValues(alpha: 0.75);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.timer_outlined, size: 15, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            'Ends in $_left',
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
