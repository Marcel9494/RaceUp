import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';

/// Markiert einen Auf- oder Abstieg zwischen zwei Ligen der Historie.
class LeagueChangeMarker extends StatelessWidget {
  final bool isPromotion;

  /// Liga nach dem Auf- oder Abstieg.
  final int newLevel;

  const LeagueChangeMarker({
    super.key,
    required this.isPromotion,
    required this.newLevel,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final color = isPromotion ? AppColors.promotion : AppColors.error;
    final league = t
        .translate('league_level')
        .replaceAll('{level}', '$newLevel');

    return Stack(
      alignment: Alignment.center,
      children: [
        Divider(height: 1.0, color: color.withValues(alpha: 0.4)),
        Container(
          padding: const EdgeInsets.fromLTRB(10.0, 6.0, 14.0, 6.0),
          decoration: BoxDecoration(
            // Deckend, damit die Linie dahinter nicht durchscheint.
            color: Color.alphaBlend(
              color.withValues(alpha: 0.14),
              AppColors.background,
            ),
            borderRadius: BorderRadius.circular(20.0),
            border: Border.all(color: color.withValues(alpha: 0.6)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isPromotion
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                size: 18.0,
                color: color,
              ),
              const SizedBox(width: 6.0),
              Flexible(
                child: Text(
                  t
                      .translate(
                        isPromotion
                            ? 'league_promoted_to'
                            : 'league_relegated_to',
                      )
                      .replaceAll('{league}', league),
                  style: const TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
