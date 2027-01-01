import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/activity_repository.dart';
import 'activity_route_event.dart';
import 'activity_route_state.dart';

/// Lädt die Strecken für eine Liste von Aktivitäten.
///
/// Jede Strecke wird erst geladen, wenn die Liste sie braucht, da sie viel
/// größer ist als die übrigen Werte einer Aktivität.
class ActivityRouteBloc extends Bloc<ActivityRouteEvent, ActivityRouteState> {
  final ActivityRepository activityRepository;
  final Set<String> _loadingIds = {};

  ActivityRouteBloc({required this.activityRepository})
    : super(const ActivityRouteState()) {
    on<LoadActivityRoute>(_onLoadActivityRoute);
  }

  Future<void> _onLoadActivityRoute(
    LoadActivityRoute event,
    Emitter<ActivityRouteState> emit,
  ) async {
    final id = event.activityId;
    if (state.routes.containsKey(id) || !_loadingIds.add(id)) {
      return;
    }
    if (state.failedIds.contains(id)) {
      emit(
        ActivityRouteState(
          routes: state.routes,
          failedIds: {...state.failedIds}..remove(id),
        ),
      );
    }
    try {
      final route = await activityRepository.loadRoute(id);
      emit(
        ActivityRouteState(
          routes: {...state.routes, id: route},
          failedIds: state.failedIds,
        ),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        ActivityRouteState(
          routes: state.routes,
          failedIds: {...state.failedIds, id},
        ),
      );
    } finally {
      _loadingIds.remove(id);
    }
  }
}
