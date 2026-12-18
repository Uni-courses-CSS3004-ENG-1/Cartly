import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/promo.dart';
import '../theme/app_theme.dart';
import 'icon_tile.dart';
import 'pressable.dart';

/// "10% off your items · NARXOZ10". Tapping copies the code,
/// ready to paste at checkout.
class PromoBanner extends StatelessWidget {
  const PromoBanner({super.key, required this.promo});

  final Promo promo;

  void _copy(BuildContext context) {
    Clipboard.setData(ClipboardData(text: promo.code));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${promo.code} copied. Paste it at checkout.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Pressable(
      onTap: () => _copy(context),
      child: Container(
        key: const Key('promoBanner'),
        margin: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        decoration: BoxDecoration(
          color: context.tint(Tints.peach),
          borderRadius: BorderRadius.circular(Radii.card),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.peach,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.local_offer_rounded,
                color: AppColors.onPeach,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    promo.label,
                    style: display(
                      18,
                      weight: FontWeight.w700,
                      color: palette.title,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tap to copy the code',
                    style: TextStyle(color: palette.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: ShapeDecoration(
                shape: StadiumBorder(
                  side: BorderSide(color: palette.brand, width: 1.5),
                ),
              ),
              child: Text(
                promo.code,
                style: TextStyle(
                  color: palette.brand,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
