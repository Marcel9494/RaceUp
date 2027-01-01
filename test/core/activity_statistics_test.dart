import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/statistics/activity_statistics.dart';
import 'package:race_up/data/helper_models/profile/activity_summary.dart';
import 'package:race_up/data/helper_models/profile/race_distance.dart';
import 'package:race_up/data/helper_models/profile/season_statistics.dart';

void main() {
  ActivitySummary run(DateTime startedAt, double distanceInMeters) {
    return ActivitySummary(
      id: 'activity',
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
    expect(statistics.averageDistanceInMeters, 15548.5);
    expect(statistics.averageDuration, const Duration(minutes: 30));
    expect(statistics.raceCounts, {
      RaceDistance.fiveKilometers: 2,
      RaceDistance.tenKilometers: 1,
      RaceDistance.halfMarathon: 1,
      RaceDistance.marathon: 1,
    });
  });

  test('merkt sich den ersten und den längsten Lauf', () {
    final statistics = calculateUserStatistics([
      run(DateTime.utc(2026, 12, 10), 5000.0),
      run(DateTime.utc(2026, 11, 20), 12000.0),
      run(DateTime.utc(2026, 10, 3), 8000.0),
    ]);
    expect(statistics.longestRunAt, DateTime.utc(2026, 11, 20));
    expect(statistics.firstRunAt, DateTime.utc(2026, 10, 3));
  });

  test('kommt ohne Läufe zurecht', () {
    final statistics = calculateUserStatistics(const []);
    expect(statistics.averageDistanceInMeters, 0.0);
    expect(statistics.averageDuration, Duration.zero);
    expect(statistics.longestRunAt, isNull);
    expect(statistics.firstRunAt, isNull);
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

  test('findet die Saison mit den meisten Kilometern', () {
    final seasons = calculateSeasonStatistics([
      run(DateTime.utc(2026, 10, 5), 8000.0),
      run(DateTime.utc(2026, 11, 5), 6000.0),
      run(DateTime.utc(2026, 11, 20), 7000.0),
    ], now: DateTime.utc(2026, 12, 10));

    final bestSeason = findBestSeason(seasons);
    expect(bestSeason.seasonStart, DateTime.utc(2026, 11));
    expect(bestSeason.distanceInMeters, 13000.0);
  });

  test('zeigt immer ein ganzes Jahr', () {
    final seasons = calculateSeasonStatistics([
      run(DateTime.utc(2025, 11, 5), 5000.0),
      run(DateTime.utc(2026, 3, 20), 7000.0),
    ], now: DateTime.utc(2026, 4, 10));

    // Vor dem ersten Lauf stehen 0 Kilometer.
    final firstYear = seasonsOfYear(seasons, year: 2025);
    expect(firstYear, hasLength(12));
    expect(firstYear.first!.seasonStart, DateTime.utc(2025));
    expect(firstYear.first!.distanceInMeters, 0.0);
    expect(firstYear[10]!.distanceInMeters, 5000.0);

    // Künftige Monate sind leer.
    final currentYear = seasonsOfYear(seasons, year: 2026);
    expect(currentYear, hasLength(12));
    expect(currentYear[2]!.distanceInMeters, 7000.0);
    expect(currentYear[3]!.distanceInMeters, 0.0);
    expect(currentYear[4], isNull);
    expect(currentYear.last, isNull);
  });

  test('zeigt jeden Tag einer Saison', () {
    final days = calculateDayStatistics(
      [
        run(DateTime.utc(2026, 11, 30, 12), 9000.0),
        run(DateTime.utc(2026, 12, 3, 7), 5000.0),
        run(DateTime.utc(2026, 12, 3, 18), 4000.0),
        // In mitteleuropäischer Zeit ist das schon der 6. Dezember.
        run(DateTime.utc(2026, 12, 5, 23, 30), 6000.0),
      ],
      start: DateTime.utc(2026, 12),
      end: DateTime.utc(2027),
      today: DateTime.utc(2026, 12, 10),
    );

    expect(days, hasLength(31));
    expect(days.first!.distanceInMeters, 0.0);
    expect(days[2]!.distanceInMeters, 9000.0);
    expect(days[2]!.runCount, 2);
    expect(days[4]!.runCount, 0);
    expect(days[5]!.distanceInMeters, 6000.0);
    expect(days[9]!.day, DateTime.utc(2026, 12, 10));
    // Künftige Tage sind leer.
    expect(days[10], isNull);
    expect(days.last, isNull);
  });

  test('kennt die Länge von Monaten und Jahren', () {
    int countDays(int year, [int? month]) => calculateDayStatistics(
      const [],
      start: DateTime.utc(year, month ?? 1),
      end: month == null
          ? DateTime.utc(year + 1)
          : DateTime.utc(year, month + 1),
      today: DateTime.utc(2030),
    ).length;

    expect(countDays(2026, 2), 28);
    expect(countDays(2028, 2), 29);
    expect(countDays(2026, 3), 31);
    expect(countDays(2026, 10), 31);
    expect(countDays(2026, 11), 30);
    expect(countDays(2026), 365);
    expect(countDays(2028), 366);
  });

  test('enthält ohne Läufe nur die aktuelle Saison', () {
    final seasons = calculateSeasonStatistics(
      const [],
      now: DateTime.utc(2026, 12, 28),
    );
    expect(seasons.single.seasonStart, DateTime.utc(2026, 12));
  });
}
