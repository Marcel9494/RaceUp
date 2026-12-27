import 'package:equatable/equatable.dart';

import '../helper_models/geo_position.dart';
import '../helper_models/runner.dart';

/// Ein gelaufener Lauf mit seiner Strecke.
class Run extends Equatable {
  final String id;
  final String name;
  final Runner runner;
  final DateTime startedAt;
  final Duration duration;
  final double distanceInMeters;

  /// Punkte der Strecke vom Start bis zum Ziel.
  final List<GeoPosition> route;

  const Run({
    required this.id,
    required this.name,
    required this.runner,
    required this.startedAt,
    required this.duration,
    required this.distanceInMeters,
    required this.route,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    runner,
    startedAt,
    duration,
    distanceInMeters,
    route,
  ];
}
