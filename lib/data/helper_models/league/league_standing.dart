import 'package:equatable/equatable.dart';

import 'league_type.dart';

/// Aktueller Platz in einer Liga.
class LeagueStanding extends Equatable {
  final LeagueType type;

  /// 1 ist die höchste Liga.
  final int level;
  final int rank;

  /// Anzahl der Benutzer oder Clubs in der Liga.
  final int memberCount;

  const LeagueStanding({
    required this.type,
    required this.level,
    required this.rank,
    required this.memberCount,
  });

  @override
  List<Object?> get props => [type, level, rank, memberCount];
}
