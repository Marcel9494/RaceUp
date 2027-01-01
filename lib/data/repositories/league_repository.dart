import '../../core/utils/league/season_calculator.dart';
import '../helper_models/league/league_career.dart';
import '../helper_models/league/league_scope.dart';
import '../helper_models/league/league_season.dart';
import '../helper_models/league/league_standing.dart';
import '../helper_models/league/league_type.dart';

/// Lädt die Ligen der Benutzer.
///
/// Liefert vorerst nur Testdaten. Später kommen die Ligen aus Supabase.
class LeagueRepository {
  /// Kilometer und Anzahl der Läufe der letzten Saisons, die neueste zuerst.
  static const List<(double, int)> _testSeasonValues = [
    (96.4, 13),
    (71.2, 10),
    (58.9, 9),
    (104.7, 14),
    (21.3, 4),
    (52.6, 8),
    (88.1, 12),
    (63.4, 9),
    (49.8, 7),
    (92.5, 12),
  ];

  /// Ebene, Platz und Ergebnis zu [_testSeasonValues].
  static const List<(int, int, LeagueResult)> _testNationalHistory = [
    (4, 6, LeagueResult.promoted),
    (4, 28, LeagueResult.stayed),
    (4, 41, LeagueResult.stayed),
    (5, 4, LeagueResult.promoted),
    (4, 86, LeagueResult.relegated),
    (4, 52, LeagueResult.stayed),
    (5, 9, LeagueResult.promoted),
    (5, 34, LeagueResult.stayed),
    (5, 47, LeagueResult.stayed),
    (6, 7, LeagueResult.promoted),
  ];
  static const List<(int, int, LeagueResult)> _testInternationalHistory = [
    (6, 8, LeagueResult.promoted),
    (6, 27, LeagueResult.stayed),
    (6, 63, LeagueResult.stayed),
    (7, 6, LeagueResult.promoted),
    (7, 71, LeagueResult.stayed),
    (7, 41, LeagueResult.stayed),
    (8, 5, LeagueResult.promoted),
    (8, 33, LeagueResult.stayed),
    (8, 58, LeagueResult.stayed),
    (9, 3, LeagueResult.promoted),
  ];

  Future<LeagueCareer> loadLeagueCareer(String userId) async {
    return LeagueCareer(
      standings: {
        LeagueScope.national: LeagueStanding(
          type: LeagueType.solo,
          level: 3,
          rank: 14,
          memberCount: LeagueType.solo.size,
          distanceInMeters: 71900.0,
          promotionBorderInMeters: 98700.0,
          relegationBorderInMeters: 31500.0,
        ),
        LeagueScope.international: LeagueStanding(
          type: LeagueType.solo,
          level: 5,
          rank: 86,
          memberCount: LeagueType.solo.size,
          distanceInMeters: 24200.0,
          promotionBorderInMeters: 112600.0,
          relegationBorderInMeters: 40500.0,
        ),
      },
      histories: {
        LeagueScope.national: _createTestHistory(_testNationalHistory),
        LeagueScope.international: _createTestHistory(
          _testInternationalHistory,
        ),
      },
      isTestData: true,
    );
  }

  /// Die neueste Saison ist die letzte vor der aktuellen.
  List<LeagueSeason> _createTestHistory(
    List<(int, int, LeagueResult)> seasons,
  ) {
    final currentSeason = seasonStartOf(DateTime.now());
    return [
      for (final (index, (level, rank, result)) in seasons.indexed)
        LeagueSeason(
          seasonStart: DateTime.utc(
            currentSeason.year,
            currentSeason.month - 1 - index,
          ),
          level: level,
          rank: rank,
          result: result,
          distanceInMeters: _testSeasonValues[index].$1 * 1000.0,
          runCount: _testSeasonValues[index].$2,
        ),
    ];
  }
}
