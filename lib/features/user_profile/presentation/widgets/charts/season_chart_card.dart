import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/activity_statistics.dart';
import '../../../../../core/utils/date_formatter.dart';
import '../../../../../core/utils/distance_formatter.dart';
import '../../../../../core/utils/season_calculator.dart';
import '../../../../../core/widgets/surface_card.dart';
import '../../../../../data/helper_models/profile/activity_summary.dart';
import '../../../../../data/helper_models/profile/chart_period.dart';
import '../../../../../data/helper_models/profile/season_statistics.dart';
import '../../../../../l10n/app_localizations.dart';
import '../layout/card_header.dart';
import '../layout/profile_toggle.dart';
import 'chart_period_selector.dart';
import 'season_chart.dart';

enum _ChartMode { single, total }

/// Wert eines Monats oder Tages im Diagramm.
typedef _ChartEntry = ({DateTime date, int runCount, double distanceInMeters});

/// Zeigt den Verlauf der gelaufenen Kilometer, einzeln oder aufsummiert.
///
/// Zu sehen ist ein Jahr mit seinen Monaten oder ein Monat mit seinen Tagen.
/// Über dem Diagramm steht der Wert des ausgewählten Monats oder Tages.
class SeasonChartCard extends StatefulWidget {
  /// Lückenlos von der ersten bis zur aktuellen Saison, nie leer.
  final List<SeasonStatistics> seasons;

  /// Alle Läufe, für die Werte der einzelnen Tage.
  final List<ActivitySummary> runs;

  const SeasonChartCard({super.key, required this.seasons, required this.runs});

  @override
  State<SeasonChartCard> createState() => _SeasonChartCardState();
}

class _SeasonChartCardState extends State<SeasonChartCard> {
  /// Jeder wievielte Tag im Diagramm beschriftet ist.
  static const int _dayLabelInterval = 5;

  _ChartMode _mode = _ChartMode.single;
  late ChartPeriod _period = ChartPeriod.year(_lastSeason.year);

  /// Ausgewählter Monat oder Tag, `null` für den neuesten.
  int? _selectedIndex;

  DateTime get _firstSeason => widget.seasons.first.seasonStart;

  DateTime get _lastSeason => widget.seasons.last.seasonStart;

  bool get _isTotal => _mode == _ChartMode.total;

  void _changePeriod(ChartPeriod period) {
    setState(() {
      _period = period;
      _selectedIndex = null;
    });
  }

  /// Monate des Jahres oder Tage des Monats. Künftige sind `null`.
  List<_ChartEntry?> _createEntries() {
    if (_period.isMonth) {
      return [
        for (final day in daysOfSeason(
          widget.runs,
          seasonStart: _period.start,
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

  /// Kilometer je Eintrag, in der Gesamtansicht aufsummiert.
  List<double?> _createValues(List<_ChartEntry?> entries) {
    var total = 0.0;
    // Im Jahr zählen die Kilometer aller Jahre davor mit. Ein Monat beginnt
    // wie die Saison bei 0.
    if (!_period.isMonth) {
      for (final season in widget.seasons) {
        if (season.seasonStart.year < _period.year) {
          total += season.distanceInMeters / 1000.0;
        }
      }
    }

    final values = <double?>[];
    for (final entry in entries) {
      if (entry == null) {
        values.add(null);
        continue;
      }
      final kilometers = entry.distanceInMeters / 1000.0;
      total += kilometers;
      values.add(_isTotal ? total : kilometers);
    }
    return values;
  }

  int _findDefaultIndex(List<_ChartEntry?> entries) {
    // An den meisten Tagen gibt es keinen Lauf, daher zählt der letzte mit.
    if (_period.isMonth && !_isTotal) {
      final index = entries.lastIndexWhere(
        (entry) => entry != null && entry.runCount > 0,
      );
      if (index >= 0) {
        return index;
      }
    }
    return entries.lastIndexWhere((entry) => entry != null);
  }

  List<String> _createLabels(AppLocalizations t, int count) {
    if (_period.isMonth) {
      return [
        for (var day = 1; day <= count; day++)
          day == 1 || day % _dayLabelInterval == 0 ? '$day' : '',
      ];
    }
    return [
      for (var month = 1; month <= count; month++)
        formatShortMonth(DateTime.utc(_period.year, month), t.locale),
    ];
  }

  String _createDescription(AppLocalizations t, _ChartEntry entry) {
    final date = _period.isMonth
        ? formatDay(entry.date, t.locale)
        : formatMonth(entry.date, t.locale);
    final key = switch (_mode) {
      _ChartMode.single => 'user_profile_chart_runs',
      _ChartMode.total when _period.isMonth =>
        'user_profile_chart_season_until',
      _ChartMode.total => 'user_profile_chart_until',
    };
    return t
        .translate(key)
        .replaceAll('{date}', date)
        .replaceAll('{count}', '${entry.runCount}');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final entries = _createEntries();
    final values = _createValues(entries);
    final index = _selectedIndex ?? _findDefaultIndex(entries);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            icon: Icons.bar_chart_rounded,
            title: t.translate('user_profile_chart_title'),
            isLarge: true,
          ),
          const SizedBox(height: 14.0),
          ProfileToggle(
            labels: {
              _ChartMode.single: t.translate(
                _period.isMonth
                    ? 'user_profile_chart_day'
                    : 'user_profile_chart_season',
              ),
              _ChartMode.total: t.translate(
                _period.isMonth
                    ? 'user_profile_chart_season_total'
                    : 'user_profile_chart_total',
              ),
            },
            selected: _mode,
            onChanged: (mode) => setState(() => _mode = mode),
          ),
          const SizedBox(height: 8.0),
          ChartPeriodSelector(
            period: _period,
            firstSeason: _firstSeason,
            lastSeason: _lastSeason,
            onChanged: _changePeriod,
          ),
          const SizedBox(height: 8.0),
          Text(
            t
                .translate('run_distance')
                .replaceAll(
                  '{distance}',
                  formatDistance(values[index]!, t.locale, decimalDigits: 1),
                ),
            style: const TextStyle(fontSize: 24.0, fontWeight: FontWeight.w800),
          ),
          Text(
            _createDescription(t, entries[index]!),
            style: const TextStyle(fontSize: 13.0, color: AppColors.mutedText),
          ),
          const SizedBox(height: 12.0),
          SeasonChart(
            style: _isTotal ? SeasonChartStyle.line : SeasonChartStyle.bars,
            values: values,
            labels: _createLabels(t, entries.length),
            selectedIndex: index,
            onSelected: (index) => setState(() => _selectedIndex = index),
          ),
        ],
      ),
    );
  }
}
