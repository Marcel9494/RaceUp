import 'package:flutter/material.dart';

import '../../../../core/consts/animation_consts.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

/// Punkte unter den Onboarding-Seiten, der aktuelle ist breiter und farbig.
class OnboardingPageIndicator extends StatelessWidget {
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var page = 0; page < pageCount; page++)
            AnimatedContainer(
              duration: stateChangeDuration,
              margin: const EdgeInsets.symmetric(horizontal: 4.0),
              width: page == currentPage ? 24.0 : 8.0,
              height: 8.0,
              decoration: BoxDecoration(
                color: page == currentPage
                    ? AppColors.accent
                    : AppColors.outline,
                borderRadius: BorderRadius.circular(4.0),
              ),
            ),
        ],
      ),
    );
  }
}
