import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/formatters/distance_formatter.dart';
import '../../../../../l10n/app_localizations.dart';
import 'onboarding_animation_loop.dart';

/// Ausschnitt einer Ligatabelle, in der sich der Benutzer von Platz 13 bis in
/// die Aufstiegszone (Platz 1 bis 10) vorarbeitet.
class LeagueTableAnimation extends StatelessWidget {
  static const int _firstRank = 8;
  static const int _rowCount = 6;
  static const int _lastPromotionRow = 2;

  static const double _rowHeight = 36.0;
  static const double _rowSpacing = 6.0;
  static const double _promotionLineHeight = 24.0;
  static const double _topPadding = 8.0;

  /// Kilometer und Namenslänge der Mitläufer, von oben nach unten.
  static const List<({int distance, double nameWidth})> _opponents = [
    (distance: 88, nameWidth: 84.0),
    (distance: 81, nameWidth: 62.0),
    (distance: 76, nameWidth: 96.0),
    (distance: 72, nameWidth: 70.0),
    (distance: 68, nameWidth: 88.0),
  ];

  /// Kilometer des Benutzers vor dem ersten und nach jedem Überholen.
  static const List<int> _userDistances = [64, 69, 73, 78, 84];

  final bool isActive;

  const LeagueTableAnimation({super.key, required this.isActive});

  /// Obere Kante einer Zeile. Zwischenwerte sind für Platzwechsel erlaubt.
  static double _rowTop(double row) {
    return _topPadding +
        row * (_rowHeight + _rowSpacing) +
        _promotionLineHeight * (row - _lastPromotionRow).clamp(0.0, 1.0);
  }

  /// Berechnet Zeile und Kilometer des Benutzers.
  ///
  /// In jedem Schritt steigen zuerst die Kilometer, danach überholt er.
  static ({double row, double distance}) _userAt(double progress) {
    final steps = _userDistances.length - 1;
    final climb = const Interval(0.08, 0.78).transform(progress) * steps;

    var row = (_rowCount - 1).toDouble();
    var distance = _userDistances.first.toDouble();
    for (var step = 0; step < steps; step++) {
      final stepProgress = (climb - step).clamp(0.0, 1.0);
      row -= const Interval(
        0.4,
        0.95,
        curve: Curves.easeInOut,
      ).transform(stepProgress);
      distance +=
          (_userDistances[step + 1] - _userDistances[step]) *
          const Interval(0.0, 0.45).transform(stepProgress);
    }
    return (row: row, distance: distance);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return OnboardingAnimationLoop(
      isActive: isActive,
      duration: const Duration(milliseconds: 6500),
      builder: (context, progress) {
        final user = _userAt(progress);
        final promotionScale = const Interval(
          0.78,
          0.88,
          curve: Curves.easeOutBack,
        ).transform(progress);

        return Stack(
          children: [
            for (var row = 0; row < _rowCount; row++)
              Positioned(
                left: 0.0,
                top: _rowTop(row.toDouble()),
                width: 32.0,
                height: _rowHeight,
                child: Center(
                  child: Text(
                    '${_firstRank + row}',
                    style: TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w700,
                      color: row <= _lastPromotionRow
                          ? AppColors.promotion
                          : AppColors.mutedText,
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 0.0,
              right: 0.0,
              top: _rowTop(_lastPromotionRow.toDouble()) + _rowHeight,
              height: _promotionLineHeight + _rowSpacing,
              child: _PromotionLine(
                text: t.translate('onboarding_league_promotion_zone'),
              ),
            ),
            for (var row = 0; row < _opponents.length; row++)
              Positioned(
                left: 40.0,
                right: 0.0,
                // Rutscht eine Zeile nach unten, sobald der Benutzer überholt.
                top: _rowTop(row + (row + 1 - user.row).clamp(0.0, 1.0)),
                height: _rowHeight,
                child: _OpponentRow(
                  nameWidth: _opponents[row].nameWidth,
                  distance: t
                      .translate('onboarding_league_distance')
                      .replaceAll(
                        '{distance}',
                        formatDistance(_opponents[row].distance, t.locale),
                      ),
                ),
              ),
            Positioned(
              left: 36.0,
              right: 0.0,
              top: _rowTop(user.row) - 2.0,
              height: _rowHeight + 4.0,
              child: _UserRow(
                name: t.translate('onboarding_league_you'),
                distance: t
                    .translate('onboarding_league_distance')
                    .replaceAll(
                      '{distance}',
                      formatDistance(user.distance, t.locale),
                    ),
                promotionScale: promotionScale,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PromotionLine extends StatelessWidget {
  final String text;

  const _PromotionLine({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: 8.0),
        const Icon(
          Icons.arrow_upward_rounded,
          size: 16.0,
          color: AppColors.promotion,
        ),
        const SizedBox(width: 16.0),
        Text(
          text,
          style: const TextStyle(
            fontSize: 13.0,
            fontWeight: FontWeight.w600,
            color: AppColors.promotion,
          ),
        ),
        const SizedBox(width: 10.0),
        Expanded(
          child: Container(
            height: 2.0,
            color: AppColors.promotion.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}

class _OpponentRow extends StatelessWidget {
  final double nameWidth;
  final String distance;

  const _OpponentRow({required this.nameWidth, required this.distance});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Row(
        children: [
          Container(
            width: 20.0,
            height: 20.0,
            decoration: const BoxDecoration(
              color: AppColors.outline,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10.0),
          Container(
            width: nameWidth,
            height: 8.0,
            decoration: BoxDecoration(
              color: AppColors.outline,
              borderRadius: BorderRadius.circular(4.0),
            ),
          ),
          const Spacer(),
          Text(
            distance,
            style: const TextStyle(
              fontSize: 14.0,
              color: AppColors.mutedText,
              fontFeatures: [ui.FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _UserRow extends StatelessWidget {
  final String name;
  final String distance;
  final double promotionScale;

  const _UserRow({
    required this.name,
    required this.distance,
    required this.promotionScale,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 10.0,
            offset: Offset(0.0, 3.0),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.directions_run_rounded,
            size: 22.0,
            color: AppColors.onAccent,
          ),
          const SizedBox(width: 10.0),
          Text(
            name,
            style: const TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.w800,
              color: AppColors.onAccent,
            ),
          ),
          const SizedBox(width: 10.0),
          Transform.scale(
            scale: promotionScale,
            child: const Icon(
              Icons.arrow_circle_up_rounded,
              size: 22.0,
              color: AppColors.onAccent,
            ),
          ),
          const Spacer(),
          Text(
            distance,
            style: const TextStyle(
              fontSize: 15.0,
              fontWeight: FontWeight.w800,
              color: AppColors.onAccent,
              fontFeatures: [ui.FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
