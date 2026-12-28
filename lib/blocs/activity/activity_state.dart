import 'package:equatable/equatable.dart';

import '../../data/models/activity.dart';

sealed class ActivityState extends Equatable {
  const ActivityState();

  @override
  List<Object?> get props => [];
}

final class ActivityInitial extends ActivityState {
  const ActivityInitial();
}

final class ActivityLoading extends ActivityState {
  const ActivityLoading();
}

final class ActivityLoaded extends ActivityState {
  final List<Activity> activities;

  const ActivityLoaded({required this.activities});

  @override
  List<Object?> get props => [activities];
}

/// Die Aktivitäten konnten nicht geladen werden.
final class ActivityFailure extends ActivityState {
  const ActivityFailure();
}
