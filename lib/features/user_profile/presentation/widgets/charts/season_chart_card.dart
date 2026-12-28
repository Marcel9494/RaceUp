import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/distance_formatter.dart';
import '../../../../../core/utils/season_formatter.dart';
import '../../../../../data/helper_models/profile/season_statistics.dart';
import '../../../../../l10n/app_localizations.dart';
import '../layout/profile_surface.dart';
import '../layout/profile_toggle.dart';
import 'season_chart.dart';

enum _ChartMode { perSeason, total }

/// Zeigt den Verlauf der gelaufenen Kilometer, je Saison oder insgesamt.
///
/// Über dem Diagramm steht der Wert der ausgewählten Saison.
class SeasonChartCard extends StatefulWidget {
  /// Von der ersten bis zur aktuellen Saison, nie leer.
  final List<SeasonStatistics> seasons;

  const SeasonChartCard({super.key, required this.seasons});

  @override
  State<SeasonChartCard> createState() => _SeasonChartCardState();
}

class _SeasonChartCardState extends State<SeasonChartCard> {
  /// Mehr Balken wären auf einem Handy zu schmal.
  static const int _maxBarCount = 12;

  _ChartMode _mode = _ChartMode.perSeason;

  /// `null` steht für die aktuelle Saison.
  DateTime? _selectedSeason;

  bool get _isTotal => _mode == _ChartMode.total;

  /// Saisons der gewählten Ansicht mit ihren Kilometern.
  List<({SeasonStatistics season, double kilometers})> _createEntries() {
    final entries = <({SeasonStatistics season, double kilometers})>[];
    var total = 0.0;
    for (final season in widget.seasons) {
      final kilometers = season.distanceInMeters / 1000.0;
      total += kilometers;
      entries.add((season: season, kilometers: _isTotal ? total : kilometers));
    }
    return _isTotal || entries.length <= _maxBarCount
        ? entries
        : entries.sublist(entries.length - _maxBarCount);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final entries = _createEntries();
    final selectedIndex = entries.indexWhere(
      (entry) => entry.season.seasonStart == _selectedSeason,
    );
    final index = selectedIndex == -1 ? entries.length - 1 : selectedIndex;
    final selected = entries[index];
    final month = formatMonth(selected.season.seasonStart, t.locale);

    return ProfileSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileToggle(
            labels: {
              _ChartMode.perSeason: t.translate('user_profile_chart_season'),
              _ChartMode.total: t.translate('user_profile_chart_total'),
            },
            selected: _mode,
            onChanged: (mode) => setState(() => _mode = mode),
          ),
          const SizedBox(height: 16.0),
          Text(
            t
                .translate('run_distance')
                .replaceAll(
                  '{distance}',
                  formatDistance(
                    selected.kilometers,
                    t.locale,
                    decimalDigits: 1,
                  ),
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
                      .replaceAll('{count}', '${selected.season.runCount}'),
            style: const TextStyle(fontSize: 13.0, color: AppColors.mutedText),
          ),
          const SizedBox(height: 12.0),
          SeasonChart(
            style: _isTotal ? SeasonChartStyle.line : SeasonChartStyle.bars,
            values: [for (final entry in entries) entry.kilometers],
            labels: [
              for (final entry in entries)
                formatShortMonth(entry.season.seasonStart, t.locale),
            ],
            selectedIndex: index,
            onSelected: (index) => setState(
              () => _selectedSeason = entries[index].season.seasonStart,
            ),
          ),
        ],
      ),
    );
  }
}
