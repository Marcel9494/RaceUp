import 'package:flutter/material.dart';

import '../../../../core/consts/animation_consts.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

/// Fortschrittsbalken der Onboarding-Seiten.
///
/// Zeigt pro Seite einen schmalen Balken, der sich beim Erreichen der Seite
/// in der Signalfarbe füllt.
class OnboardingPageIndicator extends StatelessWidget {
  static const double _barHeight = 5.0;
  static const double _barSpacing = 6.0;

  final int currentPage;
  final int pageCount;

  const OnboardingPageIndicator({
    super.key,
    required this.currentPage,
    required this.pageCount,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Semantics(
      label: t
          .translate('onboarding_page_indicator')
          .replaceAll('{current}', '${currentPage + 1}')
          .replaceAll('{total}', '$pageCount'),
      child: Row(
        children: [
          for (var page = 0; page < pageCount; page++) ...[
            if (page > 0) const SizedBox(width: _barSpacing),
            Expanded(child: _buildBar(isReached: page <= currentPage)),
          ],
        ],
      ),
    );
  }

  Widget _buildBar({required bool isReached}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(_barHeight / 2.0),
      child: Container(
        height: _barHeight,
        color: AppColors.outline,
        child: AnimatedFractionallySizedBox(
          duration: pageTransitionDuration,
          curve: Curves.easeOutCubic,
          alignment: Alignment.centerLeft,
          widthFactor: isReached ? 1.0 : 0.0,
          heightFactor: 1.0,
          child: const ColoredBox(color: AppColors.accent),
        ),
      ),
    );
  }
}
