import 'package:flutter/material.dart';

import '../../../../core/consts/route_consts.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../data/helper_models/home_tab.dart';
import '../../../../data/helper_models/user_preview.dart';
import '../../../../data/models/user.dart';
import '../../../../l10n/app_localizations.dart';

/// Sidebar der Startseite mit allen Bereichen, dem eigenen Profil und den
/// Einstellungen.
class HomeDrawer extends StatelessWidget {
  final User user;
  final HomeTab selectedTab;
  final ValueChanged<HomeTab> onTabSelected;

  const HomeDrawer({
    super.key,
    required this.user,
    required this.selectedTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12.0),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 20.0),
              child: Text(
                // Gäste haben keinen Namen.
                user.name.isEmpty
                    ? t.translate('home_greeting_without_name')
                    : t
                          .translate('home_greeting')
                          .replaceAll('{name}', user.name),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 22.0,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            for (final tab in HomeTab.values)
              _HomeDrawerItem(
                icon: tab.icon,
                title: t.translate(tab.titleKey),
                isSelected: tab == selectedTab,
                onTap: () => onTabSelected(tab),
              ),
            const Divider(height: 24.0, color: AppColors.outline),
            _HomeDrawerItem(
              icon: Icons.person_rounded,
              title: t.translate('user_profile_own_title'),
              onTap: () => Navigator.of(context).pushNamed(
                userProfileRoute,
                arguments: UserPreview(id: user.id, name: user.name),
              ),
            ),
            _HomeDrawerItem(
              icon: Icons.settings_rounded,
              title: t.translate('settings_title'),
              onTap: () => Navigator.of(context).pushNamed(settingsRoute),
            ),
          ],
        ),
      ),
    );
  }
}

/// Eintrag der Sidebar. Schließt sie beim Antippen.
class _HomeDrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _HomeDrawerItem({
    required this.icon,
    required this.title,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      selected: isSelected,
      selectedTileColor: AppColors.accent.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      onTap: () {
        Scaffold.of(context).closeDrawer();
        onTap();
      },
    );
  }
}
