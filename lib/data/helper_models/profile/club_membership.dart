import 'package:equatable/equatable.dart';

import '../club_preview.dart';
import '../league/league_scope.dart';

/// Club eines Benutzers mit den aktuellen Ligen des Clubs.
class ClubMembership extends Equatable {
  final ClubPreview club;

  /// Ligaebene je Reichweite, 1 ist die höchste.
  final Map<LeagueScope, int> leagueLevels;
  final bool isTestData;

  const ClubMembership({
    required this.club,
    required this.leagueLevels,
    this.isTestData = false,
  });

  @override
  List<Object?> get props => [club, leagueLevels, isTestData];
}
