import 'package:equatable/equatable.dart';

import 'league_scope.dart';
import 'league_season.dart';
import 'league_standing.dart';

/// Aktuelle Ligen eines Benutzers und seine bisherigen Saisons.
class LeagueCareer extends Equatable {
  final Map<LeagueScope, LeagueStanding> standings;

  /// Abgeschlossene Saisons, die neueste zuerst.
  final Map<LeagueScope, List<LeagueSeason>> histories;
  final bool isTestData;

  const LeagueCareer({
    required this.standings,
    required this.histories,
    this.isTestData = false,
  });

  @override
  List<Object?> get props => [standings, histories, isTestData];
}
