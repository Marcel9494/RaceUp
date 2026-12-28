import 'package:equatable/equatable.dart';

/// Aktueller Platz in einer Liga.
class LeagueStanding extends Equatable {
  /// 1 ist die höchste Liga.
  final int level;
  final int rank;
  final int memberCount;

  const LeagueStanding({
    required this.level,
    required this.rank,
    required this.memberCount,
  });

  @override
  List<Object?> get props => [level, rank, memberCount];
}
