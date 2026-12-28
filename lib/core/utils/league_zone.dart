import '../../data/helper_models/league/league_standing.dart';
import '../consts/league_consts.dart';

/// Was mit dem aktuellen Platz am Ende der Saison passieren würde.
enum LeagueZone { promotion, stay, relegation }

/// Bestimmt die Zone in einer Sololiga.
LeagueZone calculateLeagueZone(LeagueStanding standing) {
  // Über der 1. Liga gibt es keine weitere.
  if (standing.level > 1 && standing.rank <= soloPromotionCount) {
    return LeagueZone.promotion;
  }
  return standing.rank > soloLeagueSize - soloRelegationCount
      ? LeagueZone.relegation
      : LeagueZone.stay;
}
