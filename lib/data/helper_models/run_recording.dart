import 'package:equatable/equatable.dart';

import '../../core/utils/route_codec.dart';
import 'geo_position.dart';

/// Lauf, der gerade aufgezeichnet wird oder noch nicht gespeichert ist.
class RunRecording extends Equatable {
  final DateTime startedAt;
  final Duration duration;
  final double distanceInMeters;
  final List<GeoPosition> route;

  const RunRecording({
    required this.startedAt,
    required this.duration,
    required this.distanceInMeters,
    required this.route,
  });

  /// Den Benutzer ergänzt die Datenbank.
  Map<String, dynamic> toJson() {
    return {
      'started_at': startedAt.toUtc().toIso8601String(),
      'duration_seconds': duration.inSeconds,
      'distance_meters': distanceInMeters.round(),
      'route': encodeRoute(route),
    };
  }

  @override
  List<Object?> get props => [startedAt, duration, distanceInMeters, route];
}
