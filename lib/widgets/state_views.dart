import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'icon_tile.dart';

/// Skeleton shaped like the real product grid, gently pulsing.
class LoadingGrid extends StatefulWidget {
  const LoadingGrid({super.key, this.count = 6});

  final int count;

  @override
  State<LoadingGrid> createState() => _LoadingGridState();
}

class _LoadingGridState extends State<LoadingGrid>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    Widget bar(double width) => Container(
      height: 12,
      width: width,
      decoration: BoxDecoration(
        color: palette.plinth,
        borderRadius: BorderRadius.circular(6),
      ),
    );

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid.builder(
        itemCount: widget.count,
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 230,
          mainAxisExtent: 288,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemBuilder: (context, index) => FadeTransition(
          opacity: _pulse,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(Radii.card),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: palette.plinth,
                      borderRadius: BorderRadius.circular(Radii.tile),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                bar(120),
                const SizedBox(height: 8),
                bar(48),
                const SizedBox(height: 8),
                bar(80),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Loading products…" with a spinner. Sits above the skeleton grid.
class LoadingBanner extends StatelessWidget {
  const LoadingBanner({super.key, this.text = 'Loading products…'});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const Key('loadingSpinner'),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Row(
        children: [
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(text, style: TextStyle(color: context.palette.muted)),
          ),
        ],
      ),
    );
  }
}

/// A picture, a title, one sentence and (usually) one action.
/// Used for empty lists and errors.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    this.image,
    this.icon,
    this.tint = Tints.peach,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  /// A 3D picture from assets/images, or an [icon] on a pastel circle.
  final String? image;
  final IconData? icon;
  final Color tint;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (image != null)
              Image.asset(image!, width: 170, height: 170)
            else
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: context.tint(tint),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 62, color: context.palette.brand),
              ),
            const SizedBox(height: 16),
            Text(
              title,
              style: textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: textTheme.bodyMedium?.copyWith(
                color: context.palette.muted,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: 24),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The Error state: what went wrong and a Retry button.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return MessageView(
      key: const Key('errorView'),
      icon: Icons.wifi_off_rounded,
      tint: Tints.sky,
      title: 'Something went wrong',
      message: '$message Check your connection and try again.',
      actionLabel: 'Retry',
      onAction: onRetry,
    );
  }
}

/// Thin banner above cached content when the latest refresh failed.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      key: const Key('offlineBanner'),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.line),
      ),
      child: Row(
        children: [
          Icon(Icons.wifi_off_rounded, size: 20, color: palette.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Offline · showing saved products',
              style: TextStyle(color: palette.muted, fontSize: 14),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
