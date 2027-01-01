import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/statistics/achievement_calculator.dart';
import 'package:race_up/data/helper_models/achievement/achievement.dart';
import 'package:race_up/data/helper_models/achievement/achievement_status.dart';
import 'package:race_up/data/helper_models/club_preview.dart';
import 'package:race_up/data/helper_models/league/league_career.dart';
import 'package:race_up/data/helper_models/league/league_scope.dart';
import 'package:race_up/data/helper_models/league/league_season.dart';
import 'package:race_up/data/helper_models/profile/activity_history.dart';
import 'package:race_up/data/helper_models/profile/activity_summary.dart';
import 'package:race_up/data/helper_models/profile/club_membership.dart';

void main() {
  ActivitySummary run(DateTime startedAt, double distanceInMeters) {
    return ActivitySummary(
      id: 'activity',
      startedAt: startedAt,
      duration: const Duration(minutes: 30),
      distanceInMeters: distanceInMeters,
    );
  }

  LeagueSeason season(int month, int level, int rank, LeagueResult result) {
    return LeagueSeason(
      seasonStart: DateTime.utc(2026, month),
      level: level,
      rank: rank,
      result: result,
      distanceInMeters: 50000.0,
      runCount: 8,
    );
  }

  Map<Achievement, AchievementStatus> calculate({
    List<ActivitySummary> activities = const [],
    List<LeagueSeason> history = const [],
    ClubMembership? club,
    bool isTestData = false,
  }) {
    final achievements = calculateAchievements(
      activityHistory: ActivityHistory(
        activities: activities,
        isTestData: isTestData,
      ),
      leagueCareer: LeagueCareer(
        standings: const {},
        histories: {LeagueScope.national: history},
      ),
      club: club,
    );
    return {for (final status in achievements) status.achievement: status};
  }

  test('enthält ohne Daten alle Achievements als nicht erreicht', () {
    final achievements = calculate();
    expect(achievements.keys, Achievement.values);
    expect(achievements.values.any((status) => status.isUnlocked), isFalse);
    expect(findUnlockedAchievements(achievements.values.toList()), isEmpty);
  });

  test('merkt sich, welcher Lauf ein Achievement erreicht hat', () {
    final achievements = calculate(
      activities: [
        run(DateTime.utc(2026, 11, 3), 4000.0),
        run(DateTime.utc(2026, 11, 20), 21100.0),
        run(DateTime.utc(2026, 12, 5), 42200.0),
      ],
    );
    final firstRun = achievements[Achievement.firstRun]!;
    final halfMarathon = achievements[Achievement.halfMarathon]!;
    final marathon = achievements[Achievement.marathon]!;
    expect(firstRun.unlockedAt, DateTime.utc(2026, 11, 3));
    expect(halfMarathon.unlockedAt, DateTime.utc(2026, 11, 20));
    expect(marathon.unlockedAt, DateTime.utc(2026, 12, 5));
  });

  test('berechnet den Fortschritt für offene Achievements', () {
    final achievements = calculate(
      activities: [
        run(DateTime.utc(2026, 11, 3), 30000.0),
        run(DateTime.utc(2026, 11, 20), 15000.0),
        run(DateTime.utc(2026, 12, 5), 10000.0),
      ],
    );
    expect(achievements[Achievement.totalDistance100]!.progress, 0.55);
    expect(achievements[Achievement.runCount10]!.progress, 0.3);
    // Es zählt die beste Saison, nicht die Summe.
    expect(achievements[Achievement.seasonDistance50]!.progress, 0.9);
    expect(achievements[Achievement.seasonDistance50]!.unlockedAt, isNull);
    expect(achievements[Achievement.seasonRunCount5]!.progress, 0.4);
  });

  test('zählt die Läufe jeder Saison einzeln', () {
    final achievements = calculate(
      activities: [
        for (var day = 1; day <= 4; day++)
          run(DateTime.utc(2026, 11, day, 12), 5000.0),
        for (var day = 1; day <= 6; day++)
          run(DateTime.utc(2026, 12, day, 12), 5000.0),
      ],
    );
    final fiveRuns = achievements[Achievement.seasonRunCount5]!;
    final tenRuns = achievements[Achievement.seasonRunCount10]!;
    expect(fiveRuns.unlockedAt, DateTime.utc(2026, 12, 5, 12));
    expect(tenRuns.isUnlocked, isFalse);
    expect(tenRuns.currentValue, 6.0);
  });

  test('wertet die abgeschlossenen Saisons aus', () {
    final achievements = calculate(
      // Die neueste Saison steht zuerst.
      history: [
        season(11, 2, 1, LeagueResult.promoted),
        season(10, 2, 30, LeagueResult.stayed),
        season(9, 3, 8, LeagueResult.promoted),
      ],
    );
    expect(
      achievements[Achievement.firstPromotion]!.unlockedAt,
      DateTime.utc(2026, 10),
    );
    expect(
      achievements[Achievement.seasonWin]!.unlockedAt,
      DateTime.utc(2026, 12),
    );
    expect(
      achievements[Achievement.topLeague]!.unlockedAt,
      DateTime.utc(2026, 12),
    );
  });

  test('sortiert erreichte Achievements, das neueste zuerst', () {
    final achievements = calculate(
      activities: [
        run(DateTime.utc(2026, 11, 3), 4000.0),
        run(DateTime.utc(2026, 12, 5), 6000.0),
      ],
      club: const ClubMembership(
        club: ClubPreview(id: 'club-1', name: 'Club'),
        countryCode: 'DE',
        standings: {},
        isTestData: true,
      ),
    );
    final unlocked = findUnlockedAchievements(achievements.values.toList());
    expect(unlocked.map((status) => status.achievement), [
      Achievement.fiveKilometers,
      Achievement.firstRun,
      Achievement.clubMember,
    ]);
    expect(unlocked.map((status) => status.isTestData), [false, false, true]);
  });
}
