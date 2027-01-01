import 'package:flutter/material.dart';

import '../../../../../core/consts/layout_consts.dart';
import '../../../../../core/utils/activity/pace_calculator.dart';
import '../../../../../core/utils/formatters/date_formatter.dart';
import '../../../../../core/utils/formatters/distance_formatter.dart';
import '../../../../../core/utils/formatters/run_formatter.dart';
import '../../../../../data/helper_models/profile/season_statistics.dart';
import '../../../../../data/helper_models/profile/user_statistics.dart';
import '../../../../../l10n/app_localizations.dart';
import 'statistic_card.dart';

/// Zeigt die Gesamtwerte aller Läufe eines Benutzers, zwei Karten je Reihe.
class StatisticsGrid extends StatelessWidget {
  final UserStatistics statistics;

  /// Saison mit den meisten Kilometern.
  final SeasonStatistics bestSeason;

  const StatisticsGrid({
    super.key,
    required this.statistics,
    required this.bestSeason,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final duration = statistics.totalDuration;
    final firstRunAt = statistics.firstRunAt?.toLocal();
    final longestRunAt = statistics.longestRunAt?.toLocal();

    return Column(
      spacing: cardSpacing,
      children: [
        _buildRow(
          StatisticCard(
            icon: Icons.route_rounded,
            title: t.translate('user_profile_total_distance'),
            value: _formatKilometers(t, statistics.totalDistanceInMeters),
            subtitle: firstRunAt == null
                ? t.translate('user_profile_total_distance_subtitle')
                : t
                      .translate('user_profile_total_distance_since')
                      .replaceAll(
                        '{date}',
                        formatNumericDay(firstRunAt, t.locale),
                      ),
          ),
          StatisticCard(
            icon: Icons.directions_run_rounded,
            title: t.translate('user_profile_run_count'),
            value: formatDistance(statistics.runCount, t.locale),
            subtitle: _formatAverage(
              t,
              _formatKilometers(
                t,
                statistics.averageDistanceInMeters,
                decimalDigits: 1,
              ),
            ),
          ),
        ),
        _buildRow(
          StatisticCard(
            icon: Icons.timer_rounded,
            title: t.translate('user_profile_total_duration'),
            value: t
                .translate('user_profile_duration')
                .replaceAll('{hours}', '${duration.inHours}')
                .replaceAll('{minutes}', '${duration.inMinutes.remainder(60)}'),
            subtitle: _formatAverage(
              t,
              formatDuration(statistics.averageDuration),
            ),
          ),
          StatisticCard(
            icon: Icons.speed_rounded,
            title: t.translate('user_profile_average_pace'),
            value: t
                .translate('run_pace')
                .replaceAll(
                  '{pace}',
                  formatPace(
                    calculatePace(duration, statistics.totalDistanceInMeters),
                  ),
                ),
            subtitle: t.translate('user_profile_average_pace_subtitle'),
          ),
        ),
        _buildRow(
          StatisticCard(
            icon: Icons.straighten_rounded,
            title: t.translate('user_profile_longest_run'),
            value: _formatKilometers(
              t,
              statistics.longestDistanceInMeters,
              decimalDigits: 1,
            ),
            subtitle: longestRunAt == null
                ? '-'
                : formatDay(longestRunAt, t.locale),
          ),
          StatisticCard(
            icon: Icons.emoji_events_rounded,
            title: t.translate('user_profile_best_season'),
            value: _formatKilometers(
              t,
              bestSeason.distanceInMeters,
              decimalDigits: 1,
            ),
            subtitle: formatMonth(bestSeason.seasonStart, t.locale),
          ),
        ),
      ],
    );
  }

  Widget _buildRow(Widget first, Widget second) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: cardSpacing,
        children: [
          Expanded(child: first),
          Expanded(child: second),
        ],
      ),
    );
  }

  String _formatAverage(AppLocalizations t, String value) {
    return t
        .translate('user_profile_average_per_run')
        .replaceAll('{value}', value);
  }

  String _formatKilometers(
    AppLocalizations t,
    double distanceInMeters, {
    int decimalDigits = 0,
  }) {
    return t
        .translate('run_distance')
        .replaceAll(
          '{distance}',
          formatDistance(
            distanceInMeters / 1000.0,
            t.locale,
            decimalDigits: decimalDigits,
          ),
        );
  }
}
