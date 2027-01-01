import '../../../data/helper_models/league/league_standing.dart';

/// Was mit dem aktuellen Platz am Ende der Saison passieren würde.
enum LeagueZone { promotion, stay, relegation }

/// Bestimmt die Zone in einer Liga.
LeagueZone calculateLeagueZone(LeagueStanding standing) {
  final type = standing.type;
  // Über der 1. Liga gibt es keine weitere.
  if (standing.level > 1 && standing.rank <= type.promotionCount) {
    return LeagueZone.promotion;
  }
  return standing.rank > type.size - type.relegationCount
      ? LeagueZone.relegation
      : LeagueZone.stay;
}
