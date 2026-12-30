import '../../data/helper_models/league/league_season.dart';
import '../../data/helper_models/league/league_season_group.dart';

/// Fasst aufeinanderfolgende Saisons in derselben Liga zusammen.
///
/// Kehrt der Benutzer später in eine Liga zurück, beginnt eine neue Gruppe.
List<LeagueSeasonGroup> groupSeasonsByLeague(List<LeagueSeason> seasons) {
  final groups = <List<LeagueSeason>>[];
  for (final season in seasons) {
    if (groups.isNotEmpty && groups.last.last.level == season.level) {
      groups.last.add(season);
    } else {
      groups.add([season]);
    }
  }
  return [for (final group in groups) LeagueSeasonGroup(seasons: group)];
}
