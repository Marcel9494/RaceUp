import 'package:equatable/equatable.dart';

import '../geo_position.dart';

/// Vom Gerät gemessener Punkt während eines Laufs.
class TrackPoint extends Equatable {
  final GeoPosition position;
  final DateTime recordedAt;

  /// Radius, in dem die tatsächliche Position liegt.
  final double accuracyInMeters;

  const TrackPoint({
    required this.position,
    required this.recordedAt,
    required this.accuracyInMeters,
  });

  @override
  List<Object?> get props => [position, recordedAt, accuracyInMeters];
}
