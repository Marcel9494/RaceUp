import 'package:equatable/equatable.dart';

import 'race_distance.dart';

/// Gesamtwerte aller Läufe eines Benutzers.
class UserStatistics extends Equatable {
  final int runCount;
  final double totalDistanceInMeters;
  final Duration totalDuration;
  final double longestDistanceInMeters;

  /// Zeitpunkt des längsten und des ersten Laufs. `null` ohne Läufe.
  final DateTime? longestRunAt;
  final DateTime? firstRunAt;

  /// Anzahl der Läufe je Wettkampfdistanz. Jeder Lauf zählt nur bei der
  /// längsten Distanz, die er erreicht.
  final Map<RaceDistance, int> raceCounts;

  const UserStatistics({
    required this.runCount,
    required this.totalDistanceInMeters,
    required this.totalDuration,
    required this.longestDistanceInMeters,
    required this.longestRunAt,
    required this.firstRunAt,
    required this.raceCounts,
  });

  double get averageDistanceInMeters =>
      runCount == 0 ? 0.0 : totalDistanceInMeters / runCount;

  Duration get averageDuration =>
      runCount == 0 ? Duration.zero : totalDuration ~/ runCount;

  @override
  List<Object?> get props => [
    runCount,
    totalDistanceInMeters,
    totalDuration,
    longestDistanceInMeters,
    longestRunAt,
    firstRunAt,
    raceCounts,
  ];
}
