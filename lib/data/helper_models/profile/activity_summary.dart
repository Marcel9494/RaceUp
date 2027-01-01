import 'package:equatable/equatable.dart';

/// Werte einer Aktivität für die Statistik, ohne die Strecke.
class ActivitySummary extends Equatable {
  final String id;
  final DateTime startedAt;
  final Duration duration;
  final double distanceInMeters;

  const ActivitySummary({
    required this.id,
    required this.startedAt,
    required this.duration,
    required this.distanceInMeters,
  });

  factory ActivitySummary.fromJson(Map<String, dynamic> json) {
    return ActivitySummary(
      id: json['id'] as String,
      startedAt: DateTime.parse(json['started_at'] as String),
      duration: Duration(seconds: json['duration_seconds'] as int),
      distanceInMeters: (json['distance_meters'] as int).toDouble(),
    );
  }

  @override
  List<Object?> get props => [id, startedAt, duration, distanceInMeters];
}
