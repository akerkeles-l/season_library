import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/auth_cubit.dart';
import '../models/season.dart';
import '../theme/app_theme.dart';
import '../theme/season_palette.dart';
import '../widgets/responsive_center.dart';
import '../widgets/section_header.dart';

/// Profile / Settings (opened from the AppBar of Home): login state, username,
/// email, dark mode, notes, saved books and a few simple settings.
///
/// The login state comes from the AuthCubit (BlocBuilder). Everything else
/// comes from AppShell, and every change is reported back through a callback.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.userName,
    required this.season,
    required this.showPrices,
    required this.savedCount,
    required this.readingCount,
    required this.finishedCount,
    required this.cartCount,
    required this.onLogin,
    required this.onLogout,
    required this.onSeasonChanged,
    required this.isDarkMode,
    required this.onDarkModeChanged,
    required this.onOpenNotes,
    required this.onOpenSavedBooks,
    required this.onShowPricesChanged,
    required this.onBack,
  });

  /// The saved `user_display_name`, or "Guest User".
  final String userName;
  final Season season;
  final bool showPrices;
  final int savedCount;
  final int readingCount;
  final int finishedCount;
  final int cartCount;
  final VoidCallback onLogin;
  final VoidCallback onLogout;
  final ValueChanged<Season> onSeasonChanged;
  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;
  final VoidCallback onOpenNotes;
  final VoidCallback onOpenSavedBooks;
  final ValueChanged<bool> onShowPricesChanged;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: onBack,
        ),
        title: const Text('Profile & Settings'),
      ),
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 700,
          child: BlocBuilder<AuthCubit, AuthState>(
            builder: (context, auth) {
              final signedIn = auth is AuthSuccess;
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  Text('Profile', style: textTheme.headlineMedium),
                  const SizedBox(height: 16),
                  if (auth is AuthSuccess)
                    _buildUserCard(context, auth)
                  else
                    _buildGuestCard(context),
                  const SectionHeader(title: 'Your reading at a glance'),
                  _buildStats(context),
                  const SectionHeader(title: 'Collection'),
                  _buildPreferences(context),
                  const SectionHeader(title: 'Settings'),
                  _buildSettings(context, signedIn),
                  const SectionHeader(title: 'About this build'),
                  _buildAboutCard(context),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, {required Widget child}) {
    final p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.creamLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.beige),
      ),
      child: child,
    );
  }

  Widget _buildGuestCard(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return _card(
      context,
      child: Column(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: p.beige,
            child: Icon(Icons.person_outline, size: 40, color: p.coffee),
          ),
          const SizedBox(height: 12),
          Text(userName, style: textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            'You are browsing as a guest. Log in with the demo account.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: p.coffee),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onLogin,
              icon: const Icon(Icons.login),
              label: const Text('Log in'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(BuildContext context, AuthSuccess user) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return _card(
      context,
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: p.terracotta,
            child: Text(
              user.username.isEmpty ? '?' : user.username[0].toUpperCase(),
              style: AppTheme.serif(size: 28, color: p.cream),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            user.username,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            user.email,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: p.coffee),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(BuildContext context) {
    final p = context.palette;
    final stats = <(IconData, String, int)>[
      (Icons.favorite_border, 'Saved', savedCount),
      (Icons.auto_stories_outlined, 'Reading', readingCount),
      (Icons.check_circle_outline, 'Finished', finishedCount),
      (Icons.shopping_cart_outlined, 'In cart', cartCount),
    ];
    return LayoutBuilder(
      builder: (layoutContext, constraints) {
        final tileWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final stat in stats)
              SizedBox(
                width: tileWidth,
                child: _card(
                  context,
                  child: Row(
                    children: [
                      Icon(stat.$1, color: p.terracotta),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${stat.$3}', style: AppTheme.serif(size: 22)),
                            Text(
                              stat.$2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: p.coffee),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildPreferences(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return _card(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Current season', style: textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in Season.values)
                ChoiceChip(
                  avatar: Icon(option.icon, size: 18),
                  label: Text(option.label),
                  selected: option == season,
                  showCheckmark: false,
                  onSelected: (_) => onSeasonChanged(option),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettings(BuildContext context, bool isSignedIn) {
    return _card(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Dark mode'),
            subtitle: const Text('Saved on this device.'),
            value: isDarkMode,
            onChanged: onDarkModeChanged,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.edit_note),
            title: const Text('My name & notes'),
            subtitle: const Text('Saved on this device.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: onOpenNotes,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.bookmarks_outlined),
            title: const Text('Saved books'),
            subtitle: const Text('Favorites and reading status.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: onOpenSavedBooks,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Show prices in book lists'),
            subtitle: const Text('The details page always shows the price.'),
            value: showPrices,
            onChanged: onShowPricesChanged,
          ),
          if (isSignedIn) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onLogout,
                icon: const Icon(Icons.logout),
                label: const Text('Log out'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAboutCard(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return _card(
      context,
      child: Text(
        'Autumn Pages is a university Final Project.\n\n'
        '• The 40 books are a fixed local collection. Prices are demo prices.\n'
        '• Dark mode, your display name, notes and Reading Moments are saved '
        'on the device. Saved books, reading status and the cart live only in '
        'memory and reset when the app restarts.\n'
        '• The login is a demonstration with one demo account, not real '
        'security. The cart has no checkout or payment.\n'
        '• Explore loads books from a sample online bookstore API (demo data).',
        style: textTheme.bodyMedium?.copyWith(height: 1.5),
      ),
    );
  }
}
