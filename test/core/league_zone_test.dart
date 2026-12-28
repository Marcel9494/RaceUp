import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/league_zone.dart';
import 'package:race_up/data/helper_models/league/league_standing.dart';

void main() {
  LeagueZone zoneAt(int rank, {int level = 3}) {
    return calculateLeagueZone(
      LeagueStanding(level: level, rank: rank, memberCount: 100),
    );
  }

  test('teilt die Liga in Auf- und Abstiegszone ein', () {
    expect(zoneAt(1), LeagueZone.promotion);
    expect(zoneAt(10), LeagueZone.promotion);
    expect(zoneAt(11), LeagueZone.stay);
    expect(zoneAt(80), LeagueZone.stay);
    expect(zoneAt(81), LeagueZone.relegation);
  });

  test('kennt in der 1. Liga keinen Aufstieg', () {
    expect(zoneAt(1, level: 1), LeagueZone.stay);
    expect(zoneAt(100, level: 1), LeagueZone.relegation);
  });
}
