import 'package:equatable/equatable.dart';

/// Abschnitt eines Laufs, in der Regel ein ganzer Kilometer oder eine Meile.
class ActivitySplit extends Equatable {
  /// Strecke vom Start bis zum Ende des Abschnitts.
  final double endDistanceInMeters;

  /// Zeit vom Start bis zum Ende des Abschnitts.
  final Duration elapsed;

  /// Zeit pro Kilometer in diesem Abschnitt.
  final Duration pace;

  /// `false` für die restliche Strecke nach dem letzten ganzen Kilometer oder
  /// der letzten ganzen Meile.
  final bool isFullUnit;

  const ActivitySplit({
    required this.endDistanceInMeters,
    required this.elapsed,
    required this.pace,
    this.isFullUnit = true,
  });

  @override
  List<Object?> get props => [
    endDistanceInMeters,
    elapsed,
    pace,
    isFullUnit,
  ];
}
