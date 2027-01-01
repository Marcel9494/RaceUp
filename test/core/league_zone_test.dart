import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/league/league_zone.dart';
import 'package:race_up/data/helper_models/league/league_standing.dart';
import 'package:race_up/data/helper_models/league/league_type.dart';

void main() {
  LeagueZone zoneAt(
    int rank, {
    int level = 3,
    LeagueType type = LeagueType.solo,
  }) {
    return calculateLeagueZone(
      LeagueStanding(
        type: type,
        level: level,
        rank: rank,
        memberCount: type.size,
        distanceInMeters: 0.0,
        promotionBorderInMeters: null,
        relegationBorderInMeters: null,
      ),
    );
  }

  test('teilt die Liga in Auf- und Abstiegszone ein', () {
    expect(zoneAt(1), LeagueZone.promotion);
    expect(zoneAt(10), LeagueZone.promotion);
    expect(zoneAt(11), LeagueZone.stay);
    expect(zoneAt(80), LeagueZone.stay);
    expect(zoneAt(81), LeagueZone.relegation);
  });

  test('hat in einer Clubliga eigene Zonen', () {
    LeagueZone clubZoneAt(int rank) => zoneAt(rank, type: LeagueType.club);

    expect(clubZoneAt(2), LeagueZone.promotion);
    expect(clubZoneAt(3), LeagueZone.stay);
    expect(clubZoneAt(14), LeagueZone.stay);
    expect(clubZoneAt(15), LeagueZone.relegation);
  });

  test('kennt in der 1. Liga keinen Aufstieg', () {
    expect(zoneAt(1, level: 1), LeagueZone.stay);
    expect(zoneAt(100, level: 1), LeagueZone.relegation);
  });
}
