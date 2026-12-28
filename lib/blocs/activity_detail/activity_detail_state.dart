import 'package:equatable/equatable.dart';

import '../../data/models/activity.dart';

sealed class ActivityDetailState extends Equatable {
  const ActivityDetailState();

  @override
  List<Object?> get props => [];
}

final class ActivityDetailInitial extends ActivityDetailState {
  const ActivityDetailInitial();
}

final class ActivityDetailLoading extends ActivityDetailState {
  const ActivityDetailLoading();
}

final class ActivityDetailLoaded extends ActivityDetailState {
  final Activity activity;

  const ActivityDetailLoaded({required this.activity});

  @override
  List<Object?> get props => [activity];
}

/// Die Aktivität konnte nicht geladen werden.
final class ActivityDetailFailure extends ActivityDetailState {
  const ActivityDetailFailure();
}
