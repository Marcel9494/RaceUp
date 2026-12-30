import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../data/helper_models/league/league_goal.dart';
import '../../../../../l10n/app_localizations.dart';

/// Zeigt, wie weit es bis zur Auf- oder Abstiegsgrenze ist.
///
/// Links liegt die Abstiegszone, rechts die Aufstiegszone. Der Punkt ist der
/// Benutzer oder Club, die helle Strecke sein Abstand zur Grenze.
class LeagueGoalBar extends StatelessWidget {
  static const double _height = 16.0;

  final LeagueGoal goal;

  /// In der 1. Liga gibt es keinen Aufstieg.
  final bool hasPromotion;

  const LeagueGoalBar({
    super.key,
    required this.goal,
    required this.hasPromotion,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: _height,
          child: CustomPaint(
            painter: _LeagueGoalPainter(goal: goal, hasPromotion: hasPromotion),
          ),
        ),
        const SizedBox(height: 2.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildLabel(t.translate('league_relegation')),
            if (hasPromotion) _buildLabel(t.translate('league_promotion')),
          ],
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Flexible(
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 10.5, color: AppColors.mutedText),
      ),
    );
  }
}

class _LeagueGoalPainter extends CustomPainter {
  /// Deckend, damit die Farben der Zonen nicht durchscheinen.
  static final Color _distanceColor = Color.alphaBlend(
    AppColors.accent.withValues(alpha: 0.55),
    AppColors.surface,
  );

  static const double _barHeight = 8.0;
  static const double _zoneSpacing = 2.0;

  /// Anteil der Ab- und der Aufstiegszone an der Breite.
  static const double _outerZoneFraction = 0.24;
  static const double _markerRadius = 5.0;
  static const double _markerRingWidth = 2.0;

  /// So bleibt auch ein sehr kleiner Abstand zur Grenze sichtbar.
  static const double _minDistance = 14.0;

  final LeagueGoal goal;
  final bool hasPromotion;

  const _LeagueGoalPainter({required this.goal, required this.hasPromotion});

  @override
  void paint(Canvas canvas, Size size) {
    final relegationEnd = size.width * _outerZoneFraction;
    final promotionStart = hasPromotion
        ? size.width - relegationEnd
        : size.width;
    _paintZones(canvas, size, relegationEnd, promotionStart);

    final (border, direction, space) = switch (goal.type) {
      LeagueGoalType.reachPromotion => (
        promotionStart,
        -1.0,
        promotionStart - relegationEnd - _minDistance,
      ),
      LeagueGoalType.keepPromotion => (
        promotionStart,
        1.0,
        size.width - promotionStart - _markerRadius,
      ),
      LeagueGoalType.leaveRelegation => (
        relegationEnd,
        -1.0,
        relegationEnd - _markerRadius,
      ),
      LeagueGoalType.avoidRelegation => (
        relegationEnd,
        1.0,
        promotionStart - relegationEnd - _markerRadius,
      ),
    };
    final distance =
        (goal.relativeDistance * (promotionStart - relegationEnd)).clamp(
          _minDistance,
          space < _minDistance ? _minDistance : space,
        );
    _paintDistance(
      canvas,
      border: Offset(border, size.height / 2.0),
      marker: Offset(border + direction * distance, size.height / 2.0),
    );
  }

  void _paintZones(
    Canvas canvas,
    Size size,
    double relegationEnd,
    double promotionStart,
  ) {
    const radius = Radius.circular(_barHeight / 2.0);
    final top = (size.height - _barHeight) / 2.0;
    final bottom = top + _barHeight;

    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(0.0, top, relegationEnd - _zoneSpacing / 2.0, bottom),
        topLeft: radius,
        bottomLeft: radius,
      ),
      Paint()..color = AppColors.error.withValues(alpha: 0.6),
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(
          relegationEnd + _zoneSpacing / 2.0,
          top,
          hasPromotion ? promotionStart - _zoneSpacing / 2.0 : size.width,
          bottom,
        ),
        topRight: hasPromotion ? Radius.zero : radius,
        bottomRight: hasPromotion ? Radius.zero : radius,
      ),
      Paint()..color = AppColors.outline,
    );
    if (hasPromotion) {
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(
            promotionStart + _zoneSpacing / 2.0,
            top,
            size.width,
            bottom,
          ),
          topRight: radius,
          bottomRight: radius,
        ),
        Paint()..color = AppColors.promotion.withValues(alpha: 0.6),
      );
    }
  }

  void _paintDistance(
    Canvas canvas, {
    required Offset border,
    required Offset marker,
  }) {
    canvas.drawLine(
      border,
      marker,
      Paint()
        ..strokeWidth = _barHeight
        ..color = _distanceColor,
    );
    // Die Linie markiert die Grenze.
    canvas.drawLine(
      Offset(border.dx, 0.0),
      Offset(border.dx, border.dy * 2.0),
      Paint()
        ..strokeWidth = 2.0
        ..color = AppColors.text,
    );
    canvas.drawCircle(
      marker,
      _markerRadius + _markerRingWidth,
      Paint()..color = AppColors.surface,
    );
    canvas.drawCircle(
      marker,
      _markerRadius,
      Paint()..color = AppColors.accent,
    );
  }

  @override
  bool shouldRepaint(_LeagueGoalPainter oldDelegate) =>
      oldDelegate.goal != goal || oldDelegate.hasPromotion != hasPromotion;
}
