import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/league/league_season_grouper.dart';
import 'package:race_up/data/helper_models/league/league_season.dart';
import 'package:race_up/data/helper_models/league/league_standing.dart';
import 'package:race_up/data/helper_models/league/league_type.dart';
import 'package:race_up/data/helper_models/profile/season_statistics.dart';

void main() {
  LeagueSeason season(int month, int level, LeagueResult result) {
    return LeagueSeason(
      seasonStart: DateTime.utc(2026, month),
      level: level,
      rank: 10,
      result: result,
      distanceInMeters: 50000.0,
      runCount: 8,
    );
  }

  test('fasst aufeinanderfolgende Saisons einer Liga zusammen', () {
    final groups = groupSeasonsByLeague([
      season(11, 4, LeagueResult.promoted),
      season(10, 4, LeagueResult.stayed),
      season(9, 4, LeagueResult.stayed),
      season(8, 5, LeagueResult.promoted),
      season(7, 4, LeagueResult.relegated),
      season(6, 4, LeagueResult.stayed),
    ]);

    expect(groups.map((group) => group.level), [4, 5, 4]);
    expect(groups.map((group) => group.seasons.length), [3, 1, 2]);
    // Aufstieg in die 3. Liga, in die 4. Liga und Abstieg in die 5. Liga.
    expect(groups.map((group) => group.nextLevel), [3, 4, 5]);
  });

  test('zeigt ohne Auf- oder Abstieg keine neue Liga', () {
    final group = groupSeasonsByLeague([
      season(11, 4, LeagueResult.stayed),
      season(10, 4, LeagueResult.stayed),
    ]).single;
    expect(group.nextLevel, isNull);
  });

  test('ordnet die laufende Saison ihrer Liga zu', () {
    LeagueSeason currentSeason(int level) => createCurrentSeason(
      LeagueStanding(
        type: LeagueType.solo,
        level: level,
        rank: 14,
        memberCount: 100,
        distanceInMeters: 7700.0,
        promotionBorderInMeters: null,
        relegationBorderInMeters: null,
      ),
      SeasonStatistics(
        seasonStart: DateTime.utc(2026, 12),
        runCount: 1,
        distanceInMeters: 7700.0,
      ),
    );

    // Nach einem Aufstieg beginnt mit ihr eine neue Gruppe.
    final afterPromotion = groupSeasonsByLeague([
      currentSeason(3),
      season(11, 4, LeagueResult.promoted),
    ]);
    expect(afterPromotion.map((group) => group.level), [3, 4]);
    expect(afterPromotion.first.nextLevel, isNull);
    expect(afterPromotion.first.seasons.single.isCurrent, isTrue);
    expect(afterPromotion.first.seasons.single.runCount, 1);
    expect(afterPromotion.last.nextLevel, 3);

    final sameLeague = groupSeasonsByLeague([
      currentSeason(4),
      season(11, 4, LeagueResult.stayed),
    ]);
    expect(sameLeague.single.seasons, hasLength(2));
    expect(sameLeague.single.nextLevel, isNull);
  });

  test('kommt ohne Saisons zurecht', () {
    expect(groupSeasonsByLeague(const []), isEmpty);
  });
}
