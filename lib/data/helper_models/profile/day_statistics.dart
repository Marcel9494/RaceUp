import 'package:equatable/equatable.dart';

/// Gelaufene Kilometer eines Benutzers an einem Tag.
class DayStatistics extends Equatable {
  final DateTime day;
  final int runCount;
  final double distanceInMeters;

  const DayStatistics({
    required this.day,
    required this.runCount,
    required this.distanceInMeters,
  });

  @override
  List<Object?> get props => [day, runCount, distanceInMeters];
}
