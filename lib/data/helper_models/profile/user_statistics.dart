import 'package:equatable/equatable.dart';

import 'race_distance.dart';

/// Gesamtwerte aller Läufe eines Benutzers.
class UserStatistics extends Equatable {
  final int runCount;
  final double totalDistanceInMeters;
  final Duration totalDuration;
  final double longestDistanceInMeters;

  /// Anzahl der Läufe je Wettkampfdistanz. Jeder Lauf zählt nur bei der
  /// längsten Distanz, die er erreicht.
  final Map<RaceDistance, int> raceCounts;

  const UserStatistics({
    required this.runCount,
    required this.totalDistanceInMeters,
    required this.totalDuration,
    required this.longestDistanceInMeters,
    required this.raceCounts,
  });

  @override
  List<Object?> get props => [
    runCount,
    totalDistanceInMeters,
    totalDuration,
    longestDistanceInMeters,
    raceCounts,
  ];
}
