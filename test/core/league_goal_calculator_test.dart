import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/league/league_goal_calculator.dart';
import 'package:race_up/data/helper_models/league/league_goal.dart';
import 'package:race_up/data/helper_models/league/league_standing.dart';
import 'package:race_up/data/helper_models/league/league_type.dart';
import 'package:race_up/data/helper_models/settings/distance_unit.dart';

void main() {
  LeagueGoal goalAt(
    int rank, {
    required double distance,
    int level = 3,
    double? promotionBorder = 100000.0,
    double? relegationBorder = 20000.0,
    DistanceUnit unit = DistanceUnit.kilometers,
  }) {
    return calculateLeagueGoal(
      LeagueStanding(
        type: LeagueType.solo,
        level: level,
        rank: rank,
        memberCount: 100,
        distanceInMeters: distance,
        promotionBorderInMeters: promotionBorder,
        relegationBorderInMeters: relegationBorder,
      ),
      unit: unit,
    );
  }

  test('berechnet die fehlenden Kilometer bis zum Aufstieg', () {
    expect(
      goalAt(14, distance: 60000.0),
      const LeagueGoal(
        type: LeagueGoalType.reachPromotion,
        distanceInMeters: 40000.0,
        relativeDistance: 0.5,
      ),
    );
  });

  test('berechnet den Vorsprung in der Aufstiegszone', () {
    expect(
      goalAt(8, distance: 120000.0),
      const LeagueGoal(
        type: LeagueGoalType.keepPromotion,
        distanceInMeters: 20000.0,
        relativeDistance: 0.25,
      ),
    );
  });

  test('berechnet die fehlenden Kilometer bis zum Klassenerhalt', () {
    expect(
      goalAt(86, distance: 12000.0),
      const LeagueGoal(
        type: LeagueGoalType.leaveRelegation,
        distanceInMeters: 8000.0,
        relativeDistance: 0.1,
      ),
    );
  });

  test('zeigt in der 1. Liga den Vorsprung auf die Abstiegszone', () {
    final goal = goalAt(
      5,
      level: 1,
      distance: 30000.0,
      promotionBorder: null,
    );
    expect(goal.type, LeagueGoalType.avoidRelegation);
    expect(goal.distanceInMeters, 10000.0);
    expect(goal.relativeDistance, 0.5);
  });

  test('rundet fehlende Kilometer auf und einen Vorsprung ab', () {
    expect(goalAt(14, distance: 87610.0).distanceInMeters, 12400.0);
    expect(goalAt(8, distance: 112390.0).distanceInMeters, 12300.0);
    // Bei gleicher Strecke fehlt noch etwas zum Überholen.
    expect(goalAt(11, distance: 100000.0).distanceInMeters, 100.0);
  });

  test('rundet in Meilen auf ganze Zehntelmeilen', () {
    final goal = goalAt(14, distance: 95000.0, unit: DistanceUnit.miles);
    // 5 km sind 3,11 Meilen, aufgerundet 3,2.
    expect(goal.distanceInMeters, closeTo(3.2 * 1609.344, 0.001));
  });

  test('kommt ohne Gegner hinter der Grenze zurecht', () {
    final goal = goalAt(2, distance: 5000.0, promotionBorder: null);
    expect(goal.type, LeagueGoalType.keepPromotion);
    expect(goal.distanceInMeters, isNull);
  });

  test('funktioniert zu Beginn der Saison ohne Kilometer', () {
    final goal = goalAt(
      50,
      distance: 0.0,
      promotionBorder: 0.0,
      relegationBorder: 0.0,
    );
    expect(goal.distanceInMeters, 100.0);
    expect(goal.relativeDistance, 0.0);
  });
}
