import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/formatters/date_formatter.dart';
import '../../../../../core/utils/league/season_calculator.dart';
import '../../../../../core/utils/statistics/activity_level.dart';
import '../../../../../core/utils/statistics/activity_statistics.dart';
import '../../../../../data/helper_models/profile/activity_summary.dart';
import '../../../../../data/helper_models/profile/chart_period.dart';
import '../../../../../data/helper_models/profile/day_statistics.dart';
import '../../../../../l10n/app_localizations.dart';
import 'activity_calendar.dart';
import 'activity_heatmap.dart';
import 'activity_level_color.dart';
import 'chart_value.dart';

/// Zeigt ein Kästchen für jeden Tag eines Monats oder Jahres.
///
/// Darüber stehen die Werte des Zeitraums oder des angetippten Tages.
class ActivityGridView extends StatefulWidget {
  final ChartPeriod period;
  final List<ActivitySummary> runs;

  const ActivityGridView({super.key, required this.period, required this.runs});

  @override
  State<ActivityGridView> createState() => _ActivityGridViewState();
}

class _ActivityGridViewState extends State<ActivityGridView> {
  /// `null`, solange die Werte des ganzen Zeitraums zu sehen sind.
  DayStatistics? _selectedDay;

  /// Ein zweites Antippen hebt die Auswahl wieder auf.
  void _selectDay(DayStatistics day) {
    setState(() => _selectedDay = day == _selectedDay ? null : day);
  }

  @override
  Widget build(BuildContext context) {
    final period = widget.period;
    final days = calculateDayStatistics(
      widget.runs,
      start: period.start,
      end: period.next.start,
      today: seasonDayOf(DateTime.now()),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildValue(AppLocalizations.of(context).locale, days),
        const SizedBox(height: 14.0),
        if (period.isMonth)
          ActivityCalendar(
            firstDay: period.start,
            days: days,
            selectedDay: _selectedDay?.day,
            onSelected: _selectDay,
          )
        else
          ..._buildHalfYears(days),
        const SizedBox(height: 12.0),
        const _ActivityLevelLegend(),
      ],
    );
  }

  Widget _buildValue(Locale locale, List<DayStatistics?> days) {
    final period = widget.period;
    if (_selectedDay case final day?) {
      return ChartValue(
        distanceInMeters: day.distanceInMeters,
        date: formatDay(day.day, locale),
        runCount: day.runCount,
      );
    }
    return ChartValue(
      distanceInMeters: days.nonNulls.fold(
        0.0,
        (distance, day) => distance + day.distanceInMeters,
      ),
      date: period.isMonth
          ? formatMonth(period.start, locale)
          : '${period.year}',
      runCount: days.nonNulls.fold(0, (count, day) => count + day.runCount),
    );
  }

  /// Ein ganzes Jahr nebeneinander hätte auf dem Handy zu kleine Kästchen.
  List<Widget> _buildHalfYears(List<DayStatistics?> days) {
    final firstDay = widget.period.start;
    final secondHalf = DateTime.utc(firstDay.year, DateTime.july);
    final splitIndex = secondHalf.difference(firstDay).inDays;

    return [
      ActivityHeatmap(
        firstDay: firstDay,
        days: days.sublist(0, splitIndex),
        selectedDay: _selectedDay?.day,
        onSelected: _selectDay,
      ),
      const SizedBox(height: 10.0),
      ActivityHeatmap(
        firstDay: secondHalf,
        days: days.sublist(splitIndex),
        selectedDay: _selectedDay?.day,
        onSelected: _selectDay,
      ),
    ];
  }
}

/// Erklärt die Farben der Kästchen.
class _ActivityLevelLegend extends StatelessWidget {
  static const double _cellSize = 10.0;

  const _ActivityLevelLegend();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    const textStyle = TextStyle(fontSize: 11.0, color: AppColors.mutedText);

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: 4.0,
      children: [
        Text(t.translate('user_profile_grid_less'), style: textStyle),
        for (var level = 0; level <= maxActivityLevel; level++)
          Container(
            width: _cellSize,
            height: _cellSize,
            decoration: BoxDecoration(
              color: activityLevelColor(level),
              borderRadius: BorderRadius.circular(3.0),
            ),
          ),
        Text(t.translate('user_profile_grid_more'), style: textStyle),
      ],
    );
  }
}
