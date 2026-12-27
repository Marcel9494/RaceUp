import 'package:flutter/material.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../data/helper_models/home_tab.dart';
import '../../../../l10n/app_localizations.dart';

/// Obere Leiste der Startseite, die über dem Inhalt schwebt.
///
/// Über der Karte sorgt ein Verlauf dafür, dass der Titel lesbar bleibt.
class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final HomeTab selectedTab;

  const HomeAppBar({super.key, required this.selectedTab});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: Center(
        child: DrawerButton(
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.accent,
            side: const BorderSide(color: AppColors.outline),
          ),
        ),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(selectedTab.icon, size: 22.0, color: AppColors.accent),
          const SizedBox(width: 8.0),
          Flexible(
            child: Text(
              AppLocalizations.of(context).translate(selectedTab.titleKey),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      flexibleSpace: selectedTab == HomeTab.worldMap
          ? DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.background,
                    AppColors.background.withValues(alpha: 0.75),
                    AppColors.background.withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
              child: const SizedBox.expand(),
            )
          : null,
    );
  }
}
