import 'package:equatable/equatable.dart';

import '../club_preview.dart';
import '../league/league_scope.dart';
import '../league/league_standing.dart';

/// Club eines Benutzers mit den aktuellen Ligen des Clubs.
class ClubMembership extends Equatable {
  final ClubPreview club;

  /// Land (ISO 3166-1), in dessen nationaler Liga der Club spielt, z. B. `AT`.
  final String countryCode;
  final Map<LeagueScope, LeagueStanding> standings;
  final bool isTestData;

  const ClubMembership({
    required this.club,
    required this.countryCode,
    required this.standings,
    this.isTestData = false,
  });

  @override
  List<Object?> get props => [club, countryCode, standings, isTestData];
}
