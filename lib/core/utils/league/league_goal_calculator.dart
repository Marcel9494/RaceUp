import 'dart:math' as math;

import '../../../data/helper_models/league/league_goal.dart';
import '../../../data/helper_models/league/league_standing.dart';
import '../../../data/helper_models/settings/distance_unit.dart';
import 'league_zone.dart';

/// Berechnet, wie viele Kilometer bis zum Aufstieg oder Klassenerhalt fehlen
/// oder wie groß der Vorsprung ist.
///
/// Das Ergebnis ist auf eine Nachkommastelle in [unit] gerundet.
LeagueGoal calculateLeagueGoal(
  LeagueStanding standing, {
  DistanceUnit unit = DistanceUnit.kilometers,
}) {
  final type = switch (calculateLeagueZone(standing)) {
    LeagueZone.promotion => LeagueGoalType.keepPromotion,
    LeagueZone.relegation => LeagueGoalType.leaveRelegation,
    LeagueZone.stay when standing.level == 1 => LeagueGoalType.avoidRelegation,
    LeagueZone.stay => LeagueGoalType.reachPromotion,
  };
  final (border, otherBorder) = switch (type) {
    LeagueGoalType.reachPromotion || LeagueGoalType.keepPromotion => (
      standing.promotionBorderInMeters,
      standing.relegationBorderInMeters,
    ),
    LeagueGoalType.leaveRelegation || LeagueGoalType.avoidRelegation => (
      standing.relegationBorderInMeters,
      standing.promotionBorderInMeters,
    ),
  };
  if (border == null) {
    return LeagueGoal(
      type: type,
      distanceInMeters: null,
      relativeDistance: 1.0,
    );
  }

  final distance = (border - standing.distanceInMeters).abs();
  return LeagueGoal(
    type: type,
    distanceInMeters: _roundDistance(
      distance,
      step: unit.toMeters(0.1),
      isLead: type.isLead,
    ),
    relativeDistance: _calculateRelativeDistance(
      distance,
      // Ohne zweite Grenze zählt die Strecke ab 0 Kilometern.
      (border - (otherBorder ?? 0.0)).abs(),
    ),
  );
}

/// Rundet so, dass die fehlenden Kilometer sicher reichen und ein Vorsprung
/// nie zu groß erscheint.
double _roundDistance(
  double distance, {
  required double step,
  required bool isLead,
}) {
  final steps = distance / step;
  return (isLead ? steps.floor() : math.max(1, steps.ceil())) * step;
}

double _calculateRelativeDistance(double distance, double range) {
  if (distance <= 0.0) {
    return 0.0;
  }
  return distance >= range ? 1.0 : distance / range;
}
