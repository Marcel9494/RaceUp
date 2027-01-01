import '../../../data/helper_models/achievement/achievement.dart';
import '../../../data/helper_models/achievement/achievement_status.dart';
import '../../../data/helper_models/league/league_career.dart';
import '../../../data/helper_models/league/league_season.dart';
import '../../../data/helper_models/profile/activity_history.dart';
import '../../../data/helper_models/profile/activity_summary.dart';
import '../../../data/helper_models/profile/club_membership.dart';
import '../league/season_calculator.dart';

/// Wert, den ein Benutzer zu einem Zeitpunkt erreicht hat. Der Zeitpunkt ist
/// `null`, wenn er nicht bekannt ist.
typedef _Step = ({DateTime? reachedAt, double value});

/// Berechnet für jedes Achievement, wie weit der Benutzer ist.
List<AchievementStatus> calculateAchievements({
  required ActivityHistory activityHistory,
  required LeagueCareer leagueCareer,
  required ClubMembership? club,
}) {
  final activities = activityHistory.activities;
  // Abgeschlossene Saisons aus allen Ligen, die älteste zuerst.
  final seasons = leagueCareer.histories.values.expand((it) => it).toList()
    ..sort((a, b) => a.seasonStart.compareTo(b.seasonStart));

  return [
    for (final achievement in Achievement.values)
      switch (achievement.metric) {
        AchievementMetric.longestRun => _createStatus(
          achievement,
          activities.map(
            (activity) => (
              reachedAt: activity.startedAt,
              value: activity.distanceInMeters,
            ),
          ),
          isTestData: activityHistory.isTestData,
        ),
        AchievementMetric.totalDistance => _createStatus(
          achievement,
          _sumDistances(activities),
          isTestData: activityHistory.isTestData,
        ),
        AchievementMetric.runCount => _createStatus(
          achievement,
          _count(activities.map((activity) => activity.startedAt)),
          isTestData: activityHistory.isTestData,
        ),
        AchievementMetric.seasonDistance => _createStatus(
          achievement,
          _sumPerSeason(
            activities,
            (activity) => activity.distanceInMeters,
          ),
          isTestData: activityHistory.isTestData,
        ),
        AchievementMetric.seasonRunCount => _createStatus(
          achievement,
          _sumPerSeason(activities, (activity) => 1.0),
          isTestData: activityHistory.isTestData,
        ),
        AchievementMetric.promotionCount => _createStatus(
          achievement,
          _count(
            seasons
                .where((season) => season.result == LeagueResult.promoted)
                .map((season) => nextSeasonStart(season.seasonStart)),
          ),
          isTestData: leagueCareer.isTestData,
        ),
        AchievementMetric.seasonWinCount => _createStatus(
          achievement,
          _count(
            seasons
                .where((season) => season.rank == 1)
                .map((season) => nextSeasonStart(season.seasonStart)),
          ),
          isTestData: leagueCareer.isTestData,
        ),
        AchievementMetric.topLeague => _createStatus(
          achievement,
          _findTopLeagueSteps(seasons, leagueCareer),
          isTestData: leagueCareer.isTestData,
        ),
        AchievementMetric.clubMembership => _createStatus(
          achievement,
          [if (club != null) (reachedAt: null, value: 1.0)],
          isTestData: club?.isTestData ?? false,
        ),
      },
  ];
}

/// Gibt nur die erreichten Achievements zurück, die neuesten zuerst.
///
/// Achievements ohne bekanntes Datum stehen am Ende.
List<AchievementStatus> findUnlockedAchievements(
  List<AchievementStatus> achievements,
) {
  final unlocked = achievements.where((status) => status.isUnlocked).toList();
  return [
    ...unlocked.where((status) => status.unlockedAt != null).toList()
      ..sort((a, b) => b.unlockedAt!.compareTo(a.unlockedAt!)),
    ...unlocked.where((status) => status.unlockedAt == null),
  ];
}

/// [steps] sind die erreichten Werte in zeitlicher Reihenfolge.
AchievementStatus _createStatus(
  Achievement achievement,
  Iterable<_Step> steps, {
  required bool isTestData,
}) {
  var currentValue = 0.0;
  for (final step in steps) {
    if (step.value >= achievement.target) {
      return AchievementStatus(
        achievement: achievement,
        currentValue: step.value,
        unlockedAt: step.reachedAt,
        isTestData: isTestData,
      );
    }
    if (step.value > currentValue) {
      currentValue = step.value;
    }
  }
  return AchievementStatus(
    achievement: achievement,
    currentValue: currentValue,
    unlockedAt: null,
    isTestData: isTestData,
  );
}

Iterable<_Step> _count(Iterable<DateTime> dates) => dates.indexed.map(
  (entry) => (reachedAt: entry.$2, value: entry.$1 + 1.0),
);

Iterable<_Step> _sumDistances(List<ActivitySummary> activities) sync* {
  var distance = 0.0;
  for (final activity in activities) {
    distance += activity.distanceInMeters;
    yield (reachedAt: activity.startedAt, value: distance);
  }
}

/// Zählt [valueOf] in jeder Saison neu zusammen.
Iterable<_Step> _sumPerSeason(
  List<ActivitySummary> activities,
  double Function(ActivitySummary activity) valueOf,
) sync* {
  final sums = <DateTime, double>{};
  for (final activity in activities) {
    final value = valueOf(activity);
    final sum = sums.update(
      seasonStartOf(activity.startedAt),
      (sum) => sum + value,
      ifAbsent: () => value,
    );
    yield (reachedAt: activity.startedAt, value: sum);
  }
}

Iterable<_Step> _findTopLeagueSteps(
  List<LeagueSeason> seasons,
  LeagueCareer leagueCareer,
) sync* {
  for (final season in seasons) {
    if (season.level == 1) {
      yield (reachedAt: season.seasonStart, value: 1.0);
    } else if (season.level == 2 && season.result == LeagueResult.promoted) {
      yield (reachedAt: nextSeasonStart(season.seasonStart), value: 1.0);
    }
  }
  if (leagueCareer.standings.values.any((standing) => standing.level == 1)) {
    yield (reachedAt: null, value: 1.0);
  }
}
