import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/activity_repository.dart';
import 'activity_event.dart';
import 'activity_state.dart';

class ActivityBloc extends Bloc<ActivityEvent, ActivityState> {
  final ActivityRepository activityRepository;

  ActivityBloc({required this.activityRepository})
    : super(const ActivityInitial()) {
    on<LoadActivities>(_onLoadActivities);
  }

  Future<void> _onLoadActivities(
    LoadActivities event,
    Emitter<ActivityState> emit,
  ) async {
    emit(const ActivityLoading());
    try {
      final activities = await activityRepository.loadActivities(
        center: event.center,
      );
      emit(ActivityLoaded(activities: activities));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const ActivityFailure());
    }
  }
}
