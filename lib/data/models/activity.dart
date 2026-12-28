import 'package:equatable/equatable.dart';

import '../../core/utils/route_codec.dart';
import '../helper_models/geo_position.dart';
import '../helper_models/sport.dart';
import '../helper_models/user_preview.dart';

/// Eine aufgezeichnete Aktivität aus der Tabelle `activities`.
class Activity extends Equatable {
  final String id;
  final UserPreview user;
  final Sport sport;
  final DateTime startedAt;
  final Duration duration;
  final double distanceInMeters;

  /// Punkte der Strecke vom Start bis zum Ziel.
  final List<GeoPosition> route;

  const Activity({
    required this.id,
    required this.user,
    required this.sport,
    required this.startedAt,
    required this.duration,
    required this.distanceInMeters,
    required this.route,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'] as String,
      user: UserPreview.fromJson(json['user'] as Map<String, dynamic>),
      sport: Sport.values.byName(json['sport'] as String),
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
    sport,
    startedAt,
    duration,
    distanceInMeters,
    route,
  ];
}
