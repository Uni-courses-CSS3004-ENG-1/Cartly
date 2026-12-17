import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// ( −  2  + ) pill. Minus at 1 calls [onChanged] with 0 when [allowZero].
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.max = 99,
    this.allowZero = false,
    this.height = 52,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int max;
  final bool allowZero;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final min = allowZero ? 0 : 1;

    Widget button(IconData icon, String label, int next, bool enabled) {
      return IconButton(
        tooltip: label,
        onPressed: enabled ? () => onChanged(next) : null,
        icon: Icon(icon, size: 20),
        color: palette.text,
        disabledColor: palette.line,
      );
    }

    return Container(
      height: height,
      decoration: ShapeDecoration(
        shape: StadiumBorder(side: BorderSide(color: palette.line)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(
            value == 1 && allowZero
                ? Icons.delete_outline_rounded
                : Icons.remove_rounded,
            'Less',
            value - 1,
            value > min,
          ),
          SizedBox(
            width: 24,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          button(Icons.add_rounded, 'More', value + 1, value < max),
        ],
      ),
    );
  }
}
