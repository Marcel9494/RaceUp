import 'package:equatable/equatable.dart';

/// Abschnitt eines Laufs, in der Regel ein ganzer Kilometer.
class ActivitySplit extends Equatable {
  /// Strecke vom Start bis zum Ende des Abschnitts.
  final double endDistanceInMeters;

  /// Zeit vom Start bis zum Ende des Abschnitts.
  final Duration elapsed;

  /// Zeit pro Kilometer in diesem Abschnitt.
  final Duration pace;

  /// `false` für die restliche Strecke nach dem letzten vollen Kilometer.
  final bool isFullKilometer;

  const ActivitySplit({
    required this.endDistanceInMeters,
    required this.elapsed,
    required this.pace,
    this.isFullKilometer = true,
  });

  @override
  List<Object?> get props => [
    endDistanceInMeters,
    elapsed,
    pace,
    isFullKilometer,
  ];
}
