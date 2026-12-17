import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/saved_provider.dart';
import '../theme/app_theme.dart';

/// Round heart button. Filled when the product is saved.
class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.product, this.size = 36});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) {
    // watch: rebuild this heart when the saved list changes.
    final saved = context.watch<SavedProvider>().isSaved(product);
    final palette = context.palette;

    return Semantics(
      button: true,
      label: saved ? 'Remove from saved' : 'Save',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          // read: we only call a method here, no rebuild needed.
          context.read<SavedProvider>().toggle(product);
        },
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: palette.surface,
            shape: BoxShape.circle,
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(
              saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              key: ValueKey(saved),
              size: size * 0.5,
              color: saved ? AppColors.sale : palette.title,
            ),
          ),
        ),
      ),
    );
  }
}
