import 'package:equatable/equatable.dart';

enum LeagueResult { promoted, stayed, relegated }

/// Ergebnis einer abgeschlossenen Saison in einer Liga.
class LeagueSeason extends Equatable {
  /// Erster Tag der Saison.
  final DateTime seasonStart;

  /// 1 ist die höchste Liga.
  final int level;
  final int rank;
  final LeagueResult result;

  const LeagueSeason({
    required this.seasonStart,
    required this.level,
    required this.rank,
    required this.result,
  });

  @override
  List<Object?> get props => [seasonStart, level, rank, result];
}
