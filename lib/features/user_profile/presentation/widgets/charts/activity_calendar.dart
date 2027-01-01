import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/statistics/activity_level.dart';
import '../../../../../data/helper_models/profile/day_statistics.dart';
import 'activity_heatmap.dart';
import 'activity_level_color.dart';

/// Kalender für einen Monat mit einem Kästchen je Tag und einer Zeile je Woche.
class ActivityCalendar extends StatelessWidget {
  static const double _cellHeight = 36.0;
  static const double _spacing = 4.0;

  final DateTime firstDay;

  /// Ein Eintrag je Tag ab [firstDay]. Künftige Tage sind `null`.
  final List<DayStatistics?> days;
  final DateTime? selectedDay;
  final ValueChanged<DayStatistics> onSelected;

  const ActivityCalendar({
    super.key,
    required this.firstDay,
    required this.days,
    required this.selectedDay,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final leadingDays = calculateLeadingDays(context, firstDay);
    final weekCount = ((leadingDays + days.length) / DateTime.daysPerWeek)
        .ceil();

    return Column(
      spacing: _spacing,
      children: [
        Row(
          spacing: _spacing,
          children: [
            for (var column = 0; column < DateTime.daysPerWeek; column++)
              Expanded(
                child: Text(
                  localizations.narrowWeekdays[(localizations
                              .firstDayOfWeekIndex +
                          column) %
                      DateTime.daysPerWeek],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.0,
                    color: AppColors.mutedText,
                  ),
                ),
              ),
          ],
        ),
        for (var week = 0; week < weekCount; week++)
          Row(
            spacing: _spacing,
            children: [
              for (var column = 0; column < DateTime.daysPerWeek; column++)
                Expanded(
                  child: _buildCell(
                    week * DateTime.daysPerWeek + column - leadingDays,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  /// [index] liegt am Anfang und Ende des Monats auch außerhalb von [days].
  Widget _buildCell(int index) {
    if (index < 0 || index >= days.length) {
      return const SizedBox(height: _cellHeight);
    }
    final day = days[index];
    final level = day == null
        ? 0
        : calculateActivityLevel(day.distanceInMeters);

    return SizedBox(
      height: _cellHeight,
      child: Material(
        color: day == null ? futureDayColor : activityLevelColor(level),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
          side: day != null && day.day == selectedDay
              ? const BorderSide(color: AppColors.text, width: 2.0)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: day == null ? null : () => onSelected(day),
          child: Center(
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontSize: 13.0,
                fontWeight: level == 0 ? FontWeight.w400 : FontWeight.w700,
                color: switch (level) {
                  0 => AppColors.mutedText.withValues(
                    alpha: day == null ? 0.4 : 1.0,
                  ),
                  // Auf den hellen Stufen ist nur dunkle Schrift gut lesbar.
                  >= 3 => AppColors.onAccent,
                  _ => AppColors.text,
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
