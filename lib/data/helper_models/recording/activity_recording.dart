import 'package:equatable/equatable.dart';

import '../../../core/utils/route_codec.dart';
import '../geo_position.dart';
import '../sport.dart';

/// Aktivität, die gerade aufgezeichnet wird oder noch nicht gespeichert ist.
class ActivityRecording extends Equatable {
  final Sport sport;
  final DateTime startedAt;
  final Duration duration;
  final double distanceInMeters;
  final List<GeoPosition> route;

  const ActivityRecording({
    required this.sport,
    required this.startedAt,
    required this.duration,
    required this.distanceInMeters,
    required this.route,
  });

  /// Den Benutzer ergänzt die Datenbank.
  Map<String, dynamic> toJson() {
    return {
      'sport': sport.name,
      'started_at': startedAt.toUtc().toIso8601String(),
      'duration_seconds': duration.inSeconds,
      'distance_meters': distanceInMeters.round(),
      'route': encodeRoute(route),
    };
  }

  @override
  List<Object?> get props => [
    sport,
    startedAt,
    duration,
    distanceInMeters,
    route,
  ];
}
