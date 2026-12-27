import 'package:equatable/equatable.dart';

import '../../data/helper_models/geo_position.dart';

sealed class RunEvent extends Equatable {
  const RunEvent();

  @override
  List<Object?> get props => [];
}

/// Lädt die Läufe in der Umgebung von [center].
final class LoadRuns extends RunEvent {
  final GeoPosition center;

  const LoadRuns({required this.center});

  @override
  List<Object?> get props => [center];
}
