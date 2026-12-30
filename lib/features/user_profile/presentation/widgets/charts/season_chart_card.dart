import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/activity_statistics.dart';
import '../../../../../core/utils/date_formatter.dart';
import '../../../../../core/utils/distance_formatter.dart';
import '../../../../../core/widgets/surface_card.dart';
import '../../../../../data/helper_models/profile/season_statistics.dart';
import '../../../../../l10n/app_localizations.dart';
import '../layout/card_header.dart';
import '../layout/profile_toggle.dart';
import 'season_chart.dart';

enum _ChartMode { perSeason, total }

/// Zeigt den Verlauf der gelaufenen Kilometer, je Saison oder insgesamt.
///
/// Zu sehen ist immer ein Jahr von Januar bis Dezember. Über dem Diagramm steht
/// der Wert der ausgewählten Saison.
class SeasonChartCard extends StatefulWidget {
  /// Lückenlos von der ersten bis zur aktuellen Saison, nie leer.
  final List<SeasonStatistics> seasons;

  const SeasonChartCard({super.key, required this.seasons});

  @override
  State<SeasonChartCard> createState() => _SeasonChartCardState();
}

class _SeasonChartCardState extends State<SeasonChartCard> {
  _ChartMode _mode = _ChartMode.perSeason;
  late int _year = _lastYear;

  /// Ausgewählter Monat oder `null` für den neuesten im Jahr.
  int? _selectedIndex;

  int get _firstYear => widget.seasons.first.seasonStart.year;

  int get _lastYear => widget.seasons.last.seasonStart.year;

  bool get _isTotal => _mode == _ChartMode.total;

  void _changeYear(int year) {
    setState(() {
      _year = year;
      _selectedIndex = null;
    });
  }

  /// Kilometer je Monat. Künftige Monate sind `null`.
  List<double?> _createValues(List<SeasonStatistics?> year) {
    // Der Gesamtwert beginnt mit den Kilometern aller Jahre davor.
    var total = 0.0;
    for (final season in widget.seasons) {
      if (season.seasonStart.year < _year) {
        total += season.distanceInMeters / 1000.0;
      }
    }

    final values = <double?>[];
    for (final season in year) {
      if (season == null) {
        values.add(null);
        continue;
      }
      final kilometers = season.distanceInMeters / 1000.0;
      total += kilometers;
      values.add(_isTotal ? total : kilometers);
    }
    return values;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final year = seasonsOfYear(widget.seasons, year: _year);
    final values = _createValues(year);
    final index =
        _selectedIndex ?? year.lastIndexWhere((season) => season != null);
    final selected = year[index]!;
    final month = formatMonth(selected.seasonStart, t.locale);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            icon: Icons.bar_chart_rounded,
            title: t.translate('user_profile_chart_title'),
          ),
          const SizedBox(height: 14.0),
          ProfileToggle(
            labels: {
              _ChartMode.perSeason: t.translate('user_profile_chart_season'),
              _ChartMode.total: t.translate('user_profile_chart_total'),
            },
            selected: _mode,
            onChanged: (mode) => setState(() => _mode = mode),
          ),
          const SizedBox(height: 8.0),
          _YearSelector(
            year: _year,
            onPreviousPressed: _year > _firstYear
                ? () => _changeYear(_year - 1)
                : null,
            onNextPressed: _year < _lastYear
                ? () => _changeYear(_year + 1)
                : null,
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
            _isTotal
                ? t
                      .translate('user_profile_chart_until')
                      .replaceAll('{month}', month)
                : t
                      .translate('user_profile_chart_runs')
                      .replaceAll('{month}', month)
                      .replaceAll('{count}', '${selected.runCount}'),
            style: const TextStyle(fontSize: 13.0, color: AppColors.mutedText),
          ),
          const SizedBox(height: 12.0),
          SeasonChart(
            style: _isTotal ? SeasonChartStyle.line : SeasonChartStyle.bars,
            values: values,
            labels: [
              for (var month = 1; month <= DateTime.monthsPerYear; month++)
                formatMonthInitial(DateTime.utc(_year, month), t.locale),
            ],
            selectedIndex: index,
            onSelected: (index) => setState(() => _selectedIndex = index),
          ),
        ],
      ),
    );
  }
}

/// Wechselt zwischen den Jahren, in denen es Läufe gibt.
class _YearSelector extends StatelessWidget {
  final int year;
  final VoidCallback? onPreviousPressed;
  final VoidCallback? onNextPressed;

  const _YearSelector({
    required this.year,
    required this.onPreviousPressed,
    required this.onNextPressed,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: onPreviousPressed,
          tooltip: t.translate('user_profile_previous_year'),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        SizedBox(
          width: 72.0,
          child: Text(
            '$year',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w700),
          ),
        ),
        IconButton(
          onPressed: onNextPressed,
          tooltip: t.translate('user_profile_next_year'),
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}
