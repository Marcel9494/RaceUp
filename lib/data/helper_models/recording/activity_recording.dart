import 'package:equatable/equatable.dart';

import '../../../core/utils/map/route_codec.dart';
import '../geo_position.dart';
import '../sport.dart';

/// Aktivität, die gerade aufgezeichnet wird oder noch nicht gespeichert ist.
class ActivityRecording extends Equatable {
  final Sport sport;
  final DateTime startedAt;
  final Duration duration;
  final double distanceInMeters;
  final List<GeoPosition> route;

  /// Zeit seit dem Start bei jedem vollen Kilometer.
  final List<Duration> kilometerTimes;

  const ActivityRecording({
    required this.sport,
    required this.startedAt,
    required this.duration,
    required this.distanceInMeters,
    required this.route,
    required this.kilometerTimes,
  });

  /// Den Benutzer ergänzt die Datenbank.
  Map<String, dynamic> toJson() {
    return {
      'sport': sport.name,
      'started_at': startedAt.toUtc().toIso8601String(),
      'duration_seconds': duration.inSeconds,
      'distance_meters': distanceInMeters.round(),
      'route': encodeRoute(route),
      'kilometer_times': [for (final time in kilometerTimes) time.inSeconds],
    };
  }

  @override
  List<Object?> get props => [
    sport,
    startedAt,
    duration,
    distanceInMeters,
    route,
    kilometerTimes,
  ];
}
