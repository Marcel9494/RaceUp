import 'package:flutter/material.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../data/helper_models/home_tab.dart';
import '../../../../l10n/app_localizations.dart';

/// Untere Leiste der Startseite mit der Weltkarte in der Mitte.
class HomeBottomBar extends StatelessWidget {
  final HomeTab selectedTab;
  final ValueChanged<HomeTab> onTabSelected;

  const HomeBottomBar({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      padding: EdgeInsets.zero,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final tab in HomeTab.values)
            Expanded(
              child: _HomeBottomBarItem(
                tab: tab,
                isSelected: tab == selectedTab,
                onTap: () => onTabSelected(tab),
              ),
            ),
        ],
      ),
    );
  }
}

class _HomeBottomBarItem extends StatelessWidget {
  final HomeTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  const _HomeBottomBarItem({
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.accent : AppColors.mutedText;

    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64.0,
              height: 32.0,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.accent.withValues(alpha: 0.14)
                    : null,
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Icon(tab.icon, color: color),
            ),
            const SizedBox(height: 4.0),
            Text(
              AppLocalizations.of(context).translate(tab.titleKey),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.0,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
