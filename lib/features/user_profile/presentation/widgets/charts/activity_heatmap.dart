import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/formatters/date_formatter.dart';
import '../../../../../core/utils/statistics/activity_level.dart';
import '../../../../../data/helper_models/profile/day_statistics.dart';
import '../../../../../l10n/app_localizations.dart';
import 'activity_level_color.dart';

/// Raster für ein halbes Jahr mit einem Kästchen je Tag und einer Spalte je
/// Woche.
///
/// Den ausgewählten Tag zeigt die Seite als Text an, daher wird das Raster für
/// Screenreader ausgeblendet.
class ActivityHeatmap extends StatelessWidget {
  /// So viele Wochen berührt ein halbes Jahr höchstens.
  static const int _columnCount = 28;
  static const double _labelHeight = 18.0;

  final DateTime firstDay;

  /// Ein Eintrag je Tag ab [firstDay]. Künftige Tage sind `null`.
  final List<DayStatistics?> days;
  final DateTime? selectedDay;
  final ValueChanged<DayStatistics> onSelected;

  const ActivityHeatmap({
    super.key,
    required this.firstDay,
    required this.days,
    required this.selectedDay,
    required this.onSelected,
  });

  void _selectDay(Offset position, double cellExtent, int leadingDays) {
    final column = position.dx ~/ cellExtent;
    final row = (position.dy - _labelHeight) ~/ cellExtent;
    final index =
        column * DateTime.daysPerWeek +
        row.clamp(0, DateTime.daysPerWeek - 1) -
        leadingDays;
    if (index < 0 || index >= days.length) {
      return;
    }
    if (days[index] case final day?) {
      onSelected(day);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context).locale;
    final leadingDays = calculateLeadingDays(context, firstDay);

    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cellExtent = constraints.maxWidth / _columnCount;

          return GestureDetector(
            onTapUp: (details) =>
                _selectDay(details.localPosition, cellExtent, leadingDays),
            child: CustomPaint(
              size: Size(
                constraints.maxWidth,
                _labelHeight + cellExtent * DateTime.daysPerWeek,
              ),
              painter: _ActivityHeatmapPainter(
                firstDay: firstDay,
                days: days,
                selectedDay: selectedDay,
                leadingDays: leadingDays,
                cellExtent: cellExtent,
                locale: locale,
                textStyle: DefaultTextStyle.of(
                  context,
                ).style.copyWith(fontSize: 11.0, color: AppColors.mutedText),
                textScaler: MediaQuery.textScalerOf(context),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Anzahl der Tage zwischen dem Beginn der Woche und [firstDay].
///
/// Je nach Sprache beginnt die Woche am Montag oder Sonntag.
int calculateLeadingDays(BuildContext context, DateTime firstDay) {
  final firstDayOfWeek = MaterialLocalizations.of(context).firstDayOfWeekIndex;
  return (firstDay.weekday - firstDayOfWeek) % DateTime.daysPerWeek;
}

class _ActivityHeatmapPainter extends CustomPainter {
  /// Anteil eines Kästchens am Platz, der Rest ist Abstand.
  static const double _cellFraction = 0.82;
  static const double _selectionWidth = 1.5;

  final DateTime firstDay;
  final List<DayStatistics?> days;
  final DateTime? selectedDay;
  final int leadingDays;
  final double cellExtent;
  final Locale locale;
  final TextStyle textStyle;
  final TextScaler textScaler;

  const _ActivityHeatmapPainter({
    required this.firstDay,
    required this.days,
    required this.selectedDay,
    required this.leadingDays,
    required this.cellExtent,
    required this.locale,
    required this.textStyle,
    required this.textScaler,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = cellExtent * _cellFraction;
    final radius = Radius.circular(cellSize * 0.28);

    for (final (index, day) in days.indexed) {
      final position = leadingDays + index;
      final cell = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          position ~/ DateTime.daysPerWeek * cellExtent,
          ActivityHeatmap._labelHeight +
              position % DateTime.daysPerWeek * cellExtent,
          cellSize,
          cellSize,
        ),
        radius,
      );
      canvas.drawRRect(
        cell,
        Paint()
          ..color = day == null
              ? futureDayColor
              : activityLevelColor(
                  calculateActivityLevel(day.distanceInMeters),
                ),
      );
      if (day != null && day.day == selectedDay) {
        canvas.drawRRect(
          cell,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = _selectionWidth
            ..color = AppColors.text,
        );
      }
      final date = firstDay.add(Duration(days: index));
      if (date.day == 1) {
        _paintMonth(canvas, date, position ~/ DateTime.daysPerWeek);
      }
    }
  }

  void _paintMonth(Canvas canvas, DateTime month, int column) {
    final label = TextPainter(
      text: TextSpan(text: formatShortMonth(month, locale), style: textStyle),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();
    label.paint(canvas, Offset(column * cellExtent, 0.0));
    label.dispose();
  }

  @override
  bool shouldRepaint(_ActivityHeatmapPainter oldDelegate) =>
      oldDelegate.firstDay != firstDay ||
      oldDelegate.days != days ||
      oldDelegate.selectedDay != selectedDay ||
      oldDelegate.leadingDays != leadingDays ||
      oldDelegate.cellExtent != cellExtent ||
      oldDelegate.locale != locale ||
      oldDelegate.textStyle != textStyle ||
      oldDelegate.textScaler != textScaler;
}
