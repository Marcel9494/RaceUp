import 'package:equatable/equatable.dart';

import '../../core/utils/route_codec.dart';
import '../helper_models/geo_position.dart';
import '../helper_models/user_preview.dart';

/// Ein gelaufener Lauf aus der Tabelle `runs`.
class Run extends Equatable {
  final String id;
  final UserPreview user;
  final DateTime startedAt;
  final Duration duration;
  final double distanceInMeters;

  /// Punkte der Strecke vom Start bis zum Ziel.
  final List<GeoPosition> route;

  const Run({
    required this.id,
    required this.user,
    required this.startedAt,
    required this.duration,
    required this.distanceInMeters,
    required this.route,
  });

  factory Run.fromJson(Map<String, dynamic> json) {
    return Run(
      id: json['id'] as String,
      user: UserPreview.fromJson(json['user'] as Map<String, dynamic>),
      startedAt: DateTime.parse(json['started_at'] as String).toLocal(),
      duration: Duration(seconds: json['duration_seconds'] as int),
      distanceInMeters: (json['distance_meters'] as int).toDouble(),
      route: decodeRoute(json['route'] as String),
    );
  }

  @override
  List<Object?> get props => [
    id,
    user,
    startedAt,
    duration,
    distanceInMeters,
    route,
  ];
}
