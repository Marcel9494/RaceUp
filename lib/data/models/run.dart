import 'package:equatable/equatable.dart';

import '../helper_models/geo_position.dart';

/// Ein gelaufener Lauf mit seiner Strecke.
class Run extends Equatable {
  final String id;
  final String name;
  final DateTime startedAt;
  final Duration duration;
  final double distanceInMeters;

  /// Punkte der Strecke vom Start bis zum Ziel.
  final List<GeoPosition> route;

  const Run({
    required this.id,
    required this.name,
    required this.startedAt,
    required this.duration,
    required this.distanceInMeters,
    required this.route,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    startedAt,
    duration,
    distanceInMeters,
    route,
  ];
}
