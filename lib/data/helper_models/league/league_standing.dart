import 'package:equatable/equatable.dart';

import 'league_type.dart';

/// Aktueller Platz eines Benutzers oder Clubs in einer Liga.
class LeagueStanding extends Equatable {
  final LeagueType type;

  /// 1 ist die höchste Liga.
  final int level;
  final int rank;

  /// Anzahl der Benutzer oder Clubs in der Liga.
  final int memberCount;

  /// In dieser Saison gelaufene Strecke.
  final double distanceInMeters;

  /// Strecke des Gegners auf der anderen Seite der Aufstiegsgrenze.
  ///
  /// In der Aufstiegszone ist das der beste Platz dahinter, sonst der letzte
  /// Platz darin. `null`, wenn es diesen Gegner nicht gibt.
  final double? promotionBorderInMeters;

  /// Strecke des Gegners auf der anderen Seite der Abstiegsgrenze.
  ///
  /// In der Abstiegszone ist das der letzte Platz davor, sonst der beste Platz
  /// darin. `null`, wenn es diesen Gegner nicht gibt.
  final double? relegationBorderInMeters;

  const LeagueStanding({
    required this.type,
    required this.level,
    required this.rank,
    required this.memberCount,
    required this.distanceInMeters,
    required this.promotionBorderInMeters,
    required this.relegationBorderInMeters,
  });

  @override
  List<Object?> get props => [
    type,
    level,
    rank,
    memberCount,
    distanceInMeters,
    promotionBorderInMeters,
    relegationBorderInMeters,
  ];
}
