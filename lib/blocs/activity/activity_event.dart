import 'package:equatable/equatable.dart';

import '../../data/helper_models/geo_position.dart';

sealed class ActivityEvent extends Equatable {
  const ActivityEvent();

  @override
  List<Object?> get props => [];
}

/// Lädt die Aktivitäten in der Umgebung von [center].
final class LoadActivities extends ActivityEvent {
  final GeoPosition center;

  const LoadActivities({required this.center});

  @override
  List<Object?> get props => [center];
}
