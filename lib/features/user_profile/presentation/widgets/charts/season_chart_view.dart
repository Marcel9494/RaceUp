import 'package:flutter/material.dart';

import '../../../../../core/utils/formatters/date_formatter.dart';
import '../../../../../core/utils/league/season_calculator.dart';
import '../../../../../core/utils/statistics/activity_statistics.dart';
import '../../../../../core/widgets/distance_unit_scope.dart';
import '../../../../../data/helper_models/profile/activity_summary.dart';
import '../../../../../data/helper_models/profile/chart_period.dart';
import '../../../../../data/helper_models/profile/season_statistics.dart';
import '../../../../../data/helper_models/settings/distance_unit.dart';
import '../../../../../l10n/app_localizations.dart';
import 'chart_value.dart';
import 'season_chart.dart';

/// Wert eines Monats oder Tages im Diagramm.
typedef _ChartEntry = ({DateTime date, int runCount, double distanceInMeters});

/// Zeigt ein Jahr mit seinen Monaten oder einen Monat mit seinen Tagen.
///
/// Über dem Diagramm steht der Wert des ausgewählten Monats oder Tages.
class SeasonChartView extends StatefulWidget {
  final ChartPeriod period;

  /// Ob die Strecken aufsummiert werden.
  final bool isTotal;
  final List<SeasonStatistics> seasons;
  final List<ActivitySummary> runs;

  const SeasonChartView({
    super.key,
    required this.period,
    required this.isTotal,
    required this.seasons,
    required this.runs,
  });

  @override
  State<SeasonChartView> createState() => _SeasonChartViewState();
}

class _SeasonChartViewState extends State<SeasonChartView> {
  /// Jeder wievielte Tag im Diagramm beschriftet ist.
  static const int _dayLabelInterval = 5;

  /// Ausgewählter Monat oder Tag, `null` für den neuesten.
  int? _selectedIndex;

  ChartPeriod get _period => widget.period;

  /// Monate des Jahres oder Tage des Monats. Künftige sind `null`.
  List<_ChartEntry?> _createEntries() {
    if (_period.isMonth) {
      return [
        for (final day in calculateDayStatistics(
          widget.runs,
          start: _period.start,
          end: _period.next.start,
          today: seasonDayOf(DateTime.now()),
        ))
          day == null
              ? null
              : (
                  date: day.day,
                  runCount: day.runCount,
                  distanceInMeters: day.distanceInMeters,
                ),
      ];
    }
    return [
      for (final season in seasonsOfYear(widget.seasons, year: _period.year))
        season == null
            ? null
            : (
                date: season.seasonStart,
                runCount: season.runCount,
                distanceInMeters: season.distanceInMeters,
              ),
    ];
  }

  /// Strecke je Eintrag in [unit], in der Gesamtansicht aufsummiert.
  List<double?> _createValues(
    List<_ChartEntry?> entries,
    DistanceUnit unit,
  ) {
    var total = 0.0;
    // Im Jahr zählen die Strecken aller Jahre davor mit. Ein Monat beginnt
    // wie die Saison bei 0.
    if (!_period.isMonth) {
      for (final season in widget.seasons) {
        if (season.seasonStart.year < _period.year) {
          total += unit.fromMeters(season.distanceInMeters);
        }
      }
    }

    final values = <double?>[];
    for (final entry in entries) {
      if (entry == null) {
        values.add(null);
        continue;
      }
      final distance = unit.fromMeters(entry.distanceInMeters);
      total += distance;
      values.add(widget.isTotal ? total : distance);
    }
    return values;
  }

  int _findDefaultIndex(List<_ChartEntry?> entries) {
    // An den meisten Tagen gibt es keinen Lauf, daher zählt der letzte mit.
    if (_period.isMonth && !widget.isTotal) {
      final index = entries.lastIndexWhere(
        (entry) => entry != null && entry.runCount > 0,
      );
      if (index >= 0) {
        return index;
      }
    }
    return entries.lastIndexWhere((entry) => entry != null);
  }

  List<String> _createLabels(Locale locale, int count) {
    if (_period.isMonth) {
      return [
        for (var day = 1; day <= count; day++)
          day == 1 || day % _dayLabelInterval == 0 ? '$day' : '',
      ];
    }
    return [
      for (var month = 1; month <= count; month++)
        formatShortMonth(DateTime.utc(_period.year, month), locale),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context).locale;
    final unit = DistanceUnitScope.of(context);
    final entries = _createEntries();
    final values = _createValues(entries, unit);
    final index = _selectedIndex ?? _findDefaultIndex(entries);
    final entry = entries[index]!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChartValue(
          distanceInMeters: unit.toMeters(values[index]!),
          date: _period.isMonth
              ? formatDay(entry.date, locale)
              : formatMonth(entry.date, locale),
          runCount: entry.runCount,
          descriptionKey: switch (widget.isTotal) {
            false => 'user_profile_chart_runs',
            true when _period.isMonth => 'user_profile_chart_season_until',
            true => 'user_profile_chart_until',
          },
        ),
        const SizedBox(height: 12.0),
        SeasonChart(
          style: widget.isTotal
              ? SeasonChartStyle.line
              : SeasonChartStyle.bars,
          values: values,
          labels: _createLabels(locale, entries.length),
          selectedIndex: index,
          onSelected: (index) => setState(() => _selectedIndex = index),
        ),
      ],
    );
  }
}
