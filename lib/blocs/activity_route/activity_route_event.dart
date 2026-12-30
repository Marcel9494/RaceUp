import 'package:equatable/equatable.dart';

sealed class ActivityRouteEvent extends Equatable {
  const ActivityRouteEvent();

  @override
  List<Object?> get props => [];
}

/// Lädt die Strecke einer Aktivität, falls sie noch nicht geladen ist.
class LoadActivityRoute extends ActivityRouteEvent {
  final String activityId;

  const LoadActivityRoute({required this.activityId});

  @override
  List<Object?> get props => [activityId];
}
