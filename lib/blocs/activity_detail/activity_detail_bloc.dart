import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/activity_repository.dart';
import 'activity_detail_event.dart';
import 'activity_detail_state.dart';

/// Lädt eine einzelne Aktivität für ihre Seite.
class ActivityDetailBloc
    extends Bloc<ActivityDetailEvent, ActivityDetailState> {
  final ActivityRepository activityRepository;

  ActivityDetailBloc({required this.activityRepository})
    : super(const ActivityDetailInitial()) {
    on<LoadActivityDetail>(_onLoadActivityDetail);
  }

  Future<void> _onLoadActivityDetail(
    LoadActivityDetail event,
    Emitter<ActivityDetailState> emit,
  ) async {
    final loadedActivity = event.link.activity;
    if (loadedActivity != null) {
      emit(ActivityDetailLoaded(activity: loadedActivity));
      return;
    }
    emit(const ActivityDetailLoading());
    try {
      final activity = await activityRepository.loadActivity(event.link.id);
      emit(ActivityDetailLoaded(activity: activity));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const ActivityDetailFailure());
    }
  }
}
