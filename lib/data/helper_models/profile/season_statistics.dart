import 'package:equatable/equatable.dart';

/// Gelaufene Kilometer eines Benutzers in einer Saison.
class SeasonStatistics extends Equatable {
  /// Erster Tag der Saison.
  final DateTime seasonStart;
  final int runCount;
  final double distanceInMeters;

  const SeasonStatistics({
    required this.seasonStart,
    required this.runCount,
    required this.distanceInMeters,
  });

  @override
  List<Object?> get props => [seasonStart, runCount, distanceInMeters];
}
