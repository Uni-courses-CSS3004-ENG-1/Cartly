import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/account_provider.dart';
import '../providers/orders_provider.dart';
import '../providers/saved_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/icon_tile.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountProvider>();
    final orders = context.watch<OrdersProvider>().orders.length;
    final saved = context.watch<SavedProvider>().count;
    final isDark = context.watch<ThemeProvider>().isDark;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            MediaQuery.paddingOf(context).bottom + 28,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
              child: Text(
                'Account',
                style: Theme.of(context).textTheme.displaySmall,
              ),
            ),
            _ProfileCard(account: account),
            const SizedBox(height: 20),
            _Group(
              children: [
                _Row(
                  icon: Icons.receipt_long_rounded,
                  tint: Tints.peach,
                  title: 'Orders',
                  value: '$orders',
                  onTap: () => context.push('/orders'),
                ),
                _Row(
                  icon: Icons.favorite_rounded,
                  tint: Tints.blush,
                  title: 'Saved',
                  value: '$saved',
                  onTap: () => context.go('/saved'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _Group(
              children: [
                _Row(
                  key: const Key('darkModeRow'),
                  icon: isDark
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  tint: Tints.lavender,
                  title: 'Dark mode',
                  trailing: Switch(
                    key: const Key('darkModeSwitch'),
                    value: isDark,
                    // read: a tap only calls a method, it does not rebuild.
                    onChanged: (value) =>
                        context.read<ThemeProvider>().setDark(value),
                  ),
                ),
                _Row(
                  icon: Icons.storefront_rounded,
                  tint: Tints.sage,
                  title: 'About Cartly',
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: 'Cartly',
                    applicationVersion: '2.0.0',
                    children: const [
                      Text(
                        'Final project for Mobile Development. '
                        'Product data comes from the free DummyJSON API.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (account.isSignedIn) ...[
              const SizedBox(height: 20),
              _Group(
                children: [
                  _Row(
                    icon: Icons.logout_rounded,
                    title: 'Sign out',
                    danger: true,
                    onTap: () => context.read<AccountProvider>().signOut(),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.account});

  final AccountProvider account;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(Radii.card),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: account.isSignedIn
                ? AppColors.peach
                : palette.field,
            child: account.isSignedIn
                ? Text(
                    account.initials,
                    style: display(22, color: AppColors.onPeach),
                  )
                : Icon(Icons.person_outline_rounded, color: palette.text),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  account.isSignedIn
                      ? account.email
                      : 'Sign in or create an account',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (!account.isSignedIn)
            FilledButton(
              key: const Key('signInButton'),
              onPressed: () => context.push('/auth'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              child: const Text('Sign in'),
            ),
        ],
      ),
    );
  }
}

/// A rounded group of rows, like iOS Settings.
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.palette.surface,
      borderRadius: BorderRadius.circular(Radii.card),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(indent: 66),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.icon,
    this.tint,
    required this.title,
    this.value,
    this.trailing,
    this.onTap,
    this.danger = false,
  });

  final IconData icon;

  /// Pastel tile behind the icon; plain icon when null (Sign out).
  final Color? tint;
  final String title;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = danger ? AppColors.sale : palette.text;

    return ListTile(
      onTap: onTap,
      minTileHeight: 56,
      leading: tint != null
          ? IconTile(icon: icon, tint: tint!)
          : SizedBox(width: 36, child: Icon(icon, color: color)),
      title: Text(
        title,
        style: TextStyle(color: color, fontWeight: FontWeight.w500),
      ),
      trailing:
          trailing ??
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (value != null)
                Text(value!, style: TextStyle(color: palette.muted)),
              if (onTap != null && !danger) ...[
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, color: palette.muted),
              ],
            ],
          ),
    );
  }
}
