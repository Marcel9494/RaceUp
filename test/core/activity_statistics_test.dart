import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/activity_statistics.dart';
import 'package:race_up/data/helper_models/profile/activity_summary.dart';
import 'package:race_up/data/helper_models/profile/race_distance.dart';
import 'package:race_up/data/helper_models/profile/season_statistics.dart';

void main() {
  ActivitySummary run(DateTime startedAt, double distanceInMeters) {
    return ActivitySummary(
      startedAt: startedAt,
      duration: const Duration(minutes: 30),
      distanceInMeters: distanceInMeters,
    );
  }

  test('fasst alle Läufe zusammen', () {
    final day = DateTime.utc(2026, 12, 10);
    final statistics = calculateUserStatistics([
      run(day, 4999.0),
      run(day, 5000.0),
      run(day, 9999.0),
      run(day, 10000.0),
      run(day, 21098.0),
      run(day, 42195.0),
    ]);

    expect(statistics.runCount, 6);
    expect(statistics.totalDistanceInMeters, 93291.0);
    expect(statistics.totalDuration, const Duration(hours: 3));
    expect(statistics.longestDistanceInMeters, 42195.0);
    expect(statistics.raceCounts, {
      RaceDistance.fiveKilometers: 2,
      RaceDistance.tenKilometers: 1,
      RaceDistance.halfMarathon: 1,
      RaceDistance.marathon: 1,
    });
  });

  test('füllt Saisons ohne Lauf bis zur aktuellen auf', () {
    final seasons = calculateSeasonStatistics([
      run(DateTime.utc(2026, 9, 5), 5000.0),
      run(DateTime.utc(2026, 9, 20), 7000.0),
      run(DateTime.utc(2026, 11, 3), 10000.0),
    ], now: DateTime.utc(2026, 12, 28));

    expect(seasons, [
      SeasonStatistics(
        seasonStart: DateTime.utc(2026, 9),
        runCount: 2,
        distanceInMeters: 12000.0,
      ),
      SeasonStatistics(
        seasonStart: DateTime.utc(2026, 10),
        runCount: 0,
        distanceInMeters: 0.0,
      ),
      SeasonStatistics(
        seasonStart: DateTime.utc(2026, 11),
        runCount: 1,
        distanceInMeters: 10000.0,
      ),
      SeasonStatistics(
        seasonStart: DateTime.utc(2026, 12),
        runCount: 0,
        distanceInMeters: 0.0,
      ),
    ]);
  });

  test('enthält ohne Läufe nur die aktuelle Saison', () {
    final seasons = calculateSeasonStatistics(
      const [],
      now: DateTime.utc(2026, 12, 28),
    );
    expect(seasons.single.seasonStart, DateTime.utc(2026, 12));
  });
}
