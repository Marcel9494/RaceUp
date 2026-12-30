import 'package:equatable/equatable.dart';

/// Worum es für einen Benutzer oder Club in seiner Liga gerade geht.
enum LeagueGoalType {
  reachPromotion('league_goal_reach_promotion'),
  keepPromotion('league_goal_keep_promotion', isLead: true),
  leaveRelegation('league_goal_leave_relegation'),

  /// In der 1. Liga, da es dort keinen Aufstieg gibt.
  avoidRelegation('league_goal_avoid_relegation', isLead: true);

  /// Übersetzungsschlüssel der Beschreibung.
  final String titleKey;

  /// Ob der Abstand ein Vorsprung ist. Sonst fehlt er noch bis zum Ziel.
  final bool isLead;

  const LeagueGoalType(this.titleKey, {this.isLead = false});
}

/// Abstand zu der Grenze, um die es für einen Benutzer oder Club gerade geht.
class LeagueGoal extends Equatable {
  final LeagueGoalType type;

  /// Auf 100 Meter gerundet. Nur bei einem Vorsprung `null`, wenn hinter der
  /// Grenze niemand ist.
  final double? distanceInMeters;

  /// Abstand im Verhältnis zur Strecke zwischen Ab- und Aufstiegsgrenze, von 0
  /// bis 1.
  final double relativeDistance;

  const LeagueGoal({
    required this.type,
    required this.distanceInMeters,
    required this.relativeDistance,
  });

  @override
  List<Object?> get props => [type, distanceInMeters, relativeDistance];
}
