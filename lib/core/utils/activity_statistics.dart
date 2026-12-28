import '../../data/helper_models/profile/activity_summary.dart';
import '../../data/helper_models/profile/race_distance.dart';
import '../../data/helper_models/profile/season_statistics.dart';
import '../../data/helper_models/profile/user_statistics.dart';
import 'season_calculator.dart';

/// Fasst alle Läufe zu Gesamtwerten zusammen.
UserStatistics calculateUserStatistics(List<ActivitySummary> activities) {
  var totalDistance = 0.0;
  var totalDuration = Duration.zero;
  var longestDistance = 0.0;
  final raceCounts = {for (final race in RaceDistance.values) race: 0};

  for (final activity in activities) {
    final distance = activity.distanceInMeters;
    totalDistance += distance;
    totalDuration += activity.duration;
    if (distance > longestDistance) {
      longestDistance = distance;
    }
    final race = _longestRaceWithin(distance);
    if (race != null) {
      raceCounts[race] = raceCounts[race]! + 1;
    }
  }
  return UserStatistics(
    runCount: activities.length,
    totalDistanceInMeters: totalDistance,
    totalDuration: totalDuration,
    longestDistanceInMeters: longestDistance,
    raceCounts: raceCounts,
  );
}

/// Berechnet die Werte je Saison, von der ersten bis zur aktuellen.
///
/// Saisons ohne Lauf sind mit 0 enthalten, damit der Verlauf keine Lücken hat.
List<SeasonStatistics> calculateSeasonStatistics(
  List<ActivitySummary> activities, {
  required DateTime now,
}) {
  final activitiesBySeason = <DateTime, List<ActivitySummary>>{};
  final currentSeason = seasonStartOf(now);
  var season = currentSeason;
  for (final activity in activities) {
    final activitySeason = seasonStartOf(activity.startedAt);
    activitiesBySeason.putIfAbsent(activitySeason, () => []).add(activity);
    if (activitySeason.isBefore(season)) {
      season = activitySeason;
    }
  }

  final seasons = <SeasonStatistics>[];
  while (!season.isAfter(currentSeason)) {
    final seasonActivities = activitiesBySeason[season] ?? const [];
    seasons.add(
      SeasonStatistics(
        seasonStart: season,
        runCount: seasonActivities.length,
        distanceInMeters: seasonActivities.fold(
          0.0,
          (distance, activity) => distance + activity.distanceInMeters,
        ),
      ),
    );
    season = nextSeasonStart(season);
  }
  return seasons;
}

RaceDistance? _longestRaceWithin(double distanceInMeters) {
  for (final race in RaceDistance.values.reversed) {
    if (distanceInMeters >= race.distanceInMeters) {
      return race;
    }
  }
  return null;
}
