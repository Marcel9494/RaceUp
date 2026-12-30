import 'package:equatable/equatable.dart';

import '../achievement/achievement_status.dart';
import '../league/league_career.dart';
import 'activity_summary.dart';
import 'club_membership.dart';
import 'season_statistics.dart';
import 'user_statistics.dart';

/// Alle Informationen für die Profilseite eines Benutzers.
class UserProfile extends Equatable {
  final DateTime registeredAt;

  /// Land (ISO 3166-1), in dessen nationaler Liga der Benutzer läuft. `null`,
  /// wenn es unbekannt ist.
  final String? countryCode;

  /// `null`, wenn der Benutzer in keinem Club ist.
  final ClubMembership? club;
  final LeagueCareer leagueCareer;

  /// Alle Achievements, auch die noch nicht erreichten.
  final List<AchievementStatus> achievements;
  final UserStatistics statistics;

  /// Lückenlos von der ersten bis zur aktuellen Saison.
  final List<SeasonStatistics> seasons;

  /// Alle Läufe, der neueste zuerst.
  final List<ActivitySummary> runs;

  /// Ob [statistics], [seasons] und [runs] erfunden sind.
  final bool hasTestStatistics;

  const UserProfile({
    required this.registeredAt,
    required this.countryCode,
    required this.club,
    required this.leagueCareer,
    required this.achievements,
    required this.statistics,
    required this.seasons,
    required this.runs,
    required this.hasTestStatistics,
  });

  SeasonStatistics get currentSeason => seasons.last;

  @override
  List<Object?> get props => [
    registeredAt,
    countryCode,
    club,
    leagueCareer,
    achievements,
    statistics,
    seasons,
    runs,
    hasTestStatistics,
  ];
}
