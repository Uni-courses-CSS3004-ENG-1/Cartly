import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/saved_provider.dart';
import '../widgets/icon_tile.dart';
import '../widgets/product_card.dart';
import '../widgets/state_views.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final saved = context.watch<SavedProvider>().products;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Text(
                  'Saved',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
            ),
            if (saved.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: MessageView(
                  icon: Icons.favorite_rounded,
                  tint: Tints.blush,
                  title: 'Nothing saved yet',
                  message: 'Tap the heart on any product to keep it here.',
                  actionLabel: 'Explore products',
                  onAction: () => context.go('/explore'),
                ),
              )
            else
              ProductGrid(products: saved, heroPrefix: 'saved'),
            SliverToBoxAdapter(
              child: SizedBox(
                height: MediaQuery.paddingOf(context).bottom + 28,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
