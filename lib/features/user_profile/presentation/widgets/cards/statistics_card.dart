import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/distance_formatter.dart';
import '../../../../../core/utils/pace_calculator.dart';
import '../../../../../core/utils/run_formatter.dart';
import '../../../../../data/helper_models/profile/race_distance.dart';
import '../../../../../data/helper_models/profile/user_statistics.dart';
import '../../../../../l10n/app_localizations.dart';
import '../layout/profile_surface.dart';

/// Zeigt die Gesamtwerte aller Läufe eines Benutzers.
class StatisticsCard extends StatelessWidget {
  final UserStatistics statistics;

  const StatisticsCard({super.key, required this.statistics});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final pace = calculatePace(
      statistics.totalDuration,
      statistics.totalDistanceInMeters,
    );

    return ProfileSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.translate('user_profile_total_distance'),
            style: const TextStyle(fontSize: 13.0, color: AppColors.mutedText),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _formatKilometers(t, statistics.totalDistanceInMeters),
              style: const TextStyle(
                fontSize: 36.0,
                height: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 16.0),
          Row(
            children: [
              _StatisticValue(
                icon: Icons.directions_run_rounded,
                label: t.translate('user_profile_run_count'),
                value: formatDistance(statistics.runCount, t.locale),
              ),
              const SizedBox(width: 12.0),
              _StatisticValue(
                icon: Icons.timer_rounded,
                label: t.translate('user_profile_total_duration'),
                value: t
                    .translate('user_profile_duration')
                    .replaceAll('{hours}', '${statistics.totalDuration.inHours}')
                    .replaceAll(
                      '{minutes}',
                      '${statistics.totalDuration.inMinutes.remainder(60)}',
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),
          Row(
            children: [
              _StatisticValue(
                icon: Icons.speed_rounded,
                label: t.translate('user_profile_average_pace'),
                value: t
                    .translate('run_pace')
                    .replaceAll('{pace}', formatPace(pace)),
              ),
              const SizedBox(width: 12.0),
              _StatisticValue(
                icon: Icons.route_rounded,
                label: t.translate('user_profile_longest_run'),
                value: _formatKilometers(
                  t,
                  statistics.longestDistanceInMeters,
                  decimalDigits: 1,
                ),
              ),
            ],
          ),
          const Divider(height: 36.0, color: AppColors.outline),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final race in RaceDistance.values)
                Expanded(
                  child: _RaceCount(
                    label: t.translate('user_profile_race_${_raceKey(race)}'),
                    count: statistics.raceCounts[race] ?? 0,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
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

  String _raceKey(RaceDistance race) => switch (race) {
    RaceDistance.fiveKilometers => '5k',
    RaceDistance.tenKilometers => '10k',
    RaceDistance.halfMarathon => 'half_marathon',
    RaceDistance.marathon => 'marathon',
  };
}

class _StatisticValue extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatisticValue({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          CircleAvatar(
            radius: 18.0,
            backgroundColor: AppColors.accent.withValues(alpha: 0.14),
            foregroundColor: AppColors.accent,
            child: Icon(icon, size: 20.0),
          ),
          const SizedBox(width: 10.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.0,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RaceCount extends StatelessWidget {
  final String label;
  final int count;

  const _RaceCount({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.0),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 22.0,
              fontWeight: FontWeight.w800,
              color: count == 0 ? AppColors.mutedText : AppColors.text,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.0,
                color: AppColors.mutedText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
