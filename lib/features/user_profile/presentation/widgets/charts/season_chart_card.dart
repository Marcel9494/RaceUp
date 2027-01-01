import 'package:flutter/material.dart';

import '../../../../../core/widgets/surface_card.dart';
import '../../../../../data/helper_models/profile/activity_summary.dart';
import '../../../../../data/helper_models/profile/chart_period.dart';
import '../../../../../data/helper_models/profile/season_statistics.dart';
import '../../../../../l10n/app_localizations.dart';
import '../layout/card_header.dart';
import '../layout/profile_toggle.dart';
import 'activity_grid_view.dart';
import 'chart_period_selector.dart';
import 'chart_view_switch.dart';
import 'season_chart_view.dart';

/// Zeigt den Verlauf der gelaufenen Kilometer für ein Jahr oder einen Monat,
/// als Diagramm oder als Raster mit einem Kästchen je Tag.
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
  ChartView _view = ChartView.chart;
  bool _isTotal = false;
  late ChartPeriod _period = ChartPeriod.year(_lastSeason.year);

  DateTime get _firstSeason => widget.seasons.first.seasonStart;

  DateTime get _lastSeason => widget.seasons.last.seasonStart;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: CardHeader(
                  icon: Icons.bar_chart_rounded,
                  title: t.translate('user_profile_chart_title'),
                  isLarge: true,
                ),
              ),
              ChartViewSwitch(
                selected: _view,
                onChanged: (view) => setState(() => _view = view),
              ),
            ],
          ),
          if (_view == ChartView.chart) ...[
            const SizedBox(height: 12.0),
            ProfileToggle(
              labels: {
                false: t.translate(
                  _period.isMonth
                      ? 'user_profile_chart_day'
                      : 'user_profile_chart_season',
                ),
                true: t.translate(
                  _period.isMonth
                      ? 'user_profile_chart_season_total'
                      : 'user_profile_chart_total',
                ),
              },
              selected: _isTotal,
              onChanged: (isTotal) => setState(() => _isTotal = isTotal),
            ),
          ],
          const SizedBox(height: 8.0),
          ChartPeriodSelector(
            period: _period,
            firstSeason: _firstSeason,
            lastSeason: _lastSeason,
            onChanged: (period) => setState(() => _period = period),
          ),
          const SizedBox(height: 8.0),
          // Der Schlüssel verwirft die Auswahl, wenn sich der Zeitraum ändert.
          switch (_view) {
            ChartView.chart => SeasonChartView(
              key: ValueKey(_period),
              period: _period,
              isTotal: _isTotal,
              seasons: widget.seasons,
              runs: widget.runs,
            ),
            ChartView.grid => ActivityGridView(
              key: ValueKey(_period),
              period: _period,
              runs: widget.runs,
            ),
          },
        ],
      ),
    );
  }
}
