import 'package:equatable/equatable.dart';

import '../league/league_career.dart';
import 'club_membership.dart';
import 'season_statistics.dart';
import 'user_statistics.dart';

/// Alle Informationen für die Profilseite eines Benutzers.
class UserProfile extends Equatable {
  final DateTime registeredAt;

  /// `null`, wenn der Benutzer in keinem Club ist.
  final ClubMembership? club;
  final LeagueCareer leagueCareer;
  final UserStatistics statistics;

  /// Lückenlos von der ersten bis zur aktuellen Saison.
  final List<SeasonStatistics> seasons;

  /// Ob [statistics] und [seasons] aus erfundenen Läufen berechnet wurden.
  final bool hasTestStatistics;

  const UserProfile({
    required this.registeredAt,
    required this.club,
    required this.leagueCareer,
    required this.statistics,
    required this.seasons,
    required this.hasTestStatistics,
  });

  @override
  List<Object?> get props => [
    registeredAt,
    club,
    leagueCareer,
    statistics,
    seasons,
    hasTestStatistics,
  ];
}
