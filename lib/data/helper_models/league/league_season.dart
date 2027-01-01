import 'package:equatable/equatable.dart';

enum LeagueResult { promoted, stayed, relegated }

/// Werte einer Saison in einer Liga.
class LeagueSeason extends Equatable {
  /// Erster Tag der Saison.
  final DateTime seasonStart;

  /// 1 ist die höchste Liga.
  final int level;
  final int rank;

  /// `null`, solange die Saison noch läuft.
  final LeagueResult? result;
  final double distanceInMeters;
  final int runCount;

  const LeagueSeason({
    required this.seasonStart,
    required this.level,
    required this.rank,
    required this.result,
    required this.distanceInMeters,
    required this.runCount,
  });

  bool get isCurrent => result == null;

  @override
  List<Object?> get props => [
    seasonStart,
    level,
    rank,
    result,
    distanceInMeters,
    runCount,
  ];
}
