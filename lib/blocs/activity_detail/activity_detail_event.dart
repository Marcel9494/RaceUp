import 'package:equatable/equatable.dart';

import '../../data/helper_models/activity_link.dart';

sealed class ActivityDetailEvent extends Equatable {
  const ActivityDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Lädt eine einzelne Aktivität mit allen Details.
final class LoadActivityDetail extends ActivityDetailEvent {
  final ActivityLink link;

  const LoadActivityDetail({required this.link});

  @override
  List<Object?> get props => [link];
}
