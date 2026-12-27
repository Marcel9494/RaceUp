import 'package:flutter/material.dart';

import '../../../../core/consts/animation_consts.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../data/helper_models/home_tab.dart';
import '../../../../l10n/app_localizations.dart';

/// Schwebende untere Leiste der Startseite mit der Weltkarte in der Mitte.
///
/// Der Inhalt der Seite ist rundherum und leicht durch die Leiste zu sehen.
class HomeBottomBar extends StatelessWidget {
  static const BorderRadius _borderRadius = BorderRadius.all(
    Radius.circular(28.0),
  );

  static const double _height = 64.0;

  /// Größer würde die Schrift nicht mehr in die Leiste passen.
  static const double _maxTextScaleFactor = 1.3;

  final HomeTab selectedTab;
  final ValueChanged<HomeTab> onTabSelected;

  const HomeBottomBar({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 12.0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.75),
            borderRadius: _borderRadius,
            border: Border.all(color: AppColors.outline),
            boxShadow: const [
              BoxShadow(
                color: Color(0x80000000),
                blurRadius: 16.0,
                // Der Schatten soll nicht durch die Leiste scheinen.
                blurStyle: BlurStyle.outer,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: _borderRadius,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: _maxTextScaleFactor,
              child: BottomAppBar(
                height: _height,
                color: Colors.transparent,
                elevation: 0.0,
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeBottomBarItem extends StatelessWidget {
  static const double _iconAreaSize = 40.0;

  final HomeTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  const _HomeBottomBarItem({
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  /// Die Weltkarte ist die Startseite und wird stärker hervorgehoben.
  bool get _isMain => tab == HomeTab.worldMap;

  BoxDecoration _buildIconDecoration() {
    if (_isMain) {
      return BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? AppColors.accent : AppColors.background,
        border: Border.all(color: AppColors.accent, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: isSelected ? 0.35 : 0.0),
            blurRadius: 14.0,
          ),
        ],
      );
    }
    return BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.accent.withValues(alpha: isSelected ? 0.14 : 0.0),
    );
  }

  Color get _iconColor {
    if (_isMain) {
      return isSelected ? AppColors.onAccent : AppColors.accent;
    }
    return isSelected ? AppColors.accent : AppColors.text;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        // Der farbige Kreis zeigt die Auswahl, daher blitzt beim Antippen nichts
        // auf.
        splashFactory: NoSplash.splashFactory,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: pageTransitionDuration,
              curve: Curves.easeOut,
              width: _iconAreaSize,
              height: _iconAreaSize,
              decoration: _buildIconDecoration(),
              child: Icon(
                tab.icon,
                size: 24.0,
                color: _iconColor,
              ),
            ),
            const SizedBox(height: 2.0),
            Text(
              AppLocalizations.of(context).translate(tab.titleKey),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.0,
                height: 1.2,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.accent : AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
