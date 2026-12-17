import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A rounded pastel square with an icon, like rows in iOS Settings.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    required this.tint,
    this.size = 36,
  });

  final IconData icon;
  final Color tint;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.tint(tint),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, size: size * 0.56, color: context.palette.brand),
    );
  }
}

/// Pastels shared by icon tiles (same family as the category tiles).
class Tints {
  static const peach = Color(0xFFFFE1CF);
  static const sage = Color(0xFFDDE8D2);
  static const butter = Color(0xFFFCEBB5);
  static const sky = Color(0xFFD3E6F3);
  static const blush = Color(0xFFF9D9DC);
  static const lavender = Color(0xFFE6DEF6);
  static const mint = Color(0xFFD3EFE3);
}
