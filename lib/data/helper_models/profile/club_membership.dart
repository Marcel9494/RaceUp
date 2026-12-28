import 'package:equatable/equatable.dart';

import '../league/league_scope.dart';

/// Club eines Benutzers mit den aktuellen Ligen des Clubs.
class ClubMembership extends Equatable {
  final String clubName;

  /// Ligaebene je Reichweite, 1 ist die höchste.
  final Map<LeagueScope, int> leagueLevels;
  final bool isTestData;

  const ClubMembership({
    required this.clubName,
    required this.leagueLevels,
    this.isTestData = false,
  });

  @override
  List<Object?> get props => [clubName, leagueLevels, isTestData];
}
