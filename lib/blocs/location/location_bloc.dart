import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/helper_models/location_request_exception.dart';
import '../../data/repositories/location_repository.dart';
import 'location_event.dart';
import 'location_state.dart';

/// Verwaltet den Zugriff auf den Standort und die aktuelle Position.
class LocationBloc extends Bloc<LocationEvent, LocationState> {
  final LocationRepository locationRepository;

  LocationBloc({required this.locationRepository})
    : super(const LocationInitial()) {
    on<LocationAccessRequested>(_onAccessRequested);
    on<CurrentPositionRequested>(_onCurrentPositionRequested);
  }

  Future<void> _onAccessRequested(
    LocationAccessRequested event,
    Emitter<LocationState> emit,
  ) async {
    // Die Karte funktioniert auch ohne Standort, daher folgt hier keine
    // Fehlermeldung.
    var hasAccess = false;
    emit(const LocationLoading(hasAccess: false));
    try {
      await locationRepository.requestAccess();
      hasAccess = true;
      emit(const LocationLoading(hasAccess: true));
      final position = await locationRepository.loadStartPosition();
      emit(LocationLoaded(position: position));
    } on LocationRequestException {
      emit(LocationInitial(hasAccess: hasAccess));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(LocationInitial(hasAccess: hasAccess));
    }
  }

  Future<void> _onCurrentPositionRequested(
    CurrentPositionRequested event,
    Emitter<LocationState> emit,
  ) async {
    if (state is LocationLoading) {
      return;
    }
    var hasAccess = state.hasAccess;
    emit(LocationLoading(hasAccess: hasAccess));
    try {
      hasAccess = false;
      await locationRepository.requestAccess();
      hasAccess = true;
      emit(const LocationLoading(hasAccess: true));
      final position = await locationRepository.loadCurrentPosition();
      emit(LocationLoaded(position: position));
    } on LocationRequestException catch (exception) {
      emit(
        LocationFailure(
          hasAccess: hasAccess,
          messageKey: _messageKeyFor(exception.type),
        ),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        LocationFailure(
          hasAccess: hasAccess,
          messageKey: _messageKeyFor(LocationErrorType.unknown),
        ),
      );
    }
  }

  String _messageKeyFor(LocationErrorType type) {
    return switch (type) {
      LocationErrorType.accessDenied => 'world_map_location_denied_error',
      LocationErrorType.accessDeniedForever =>
        'world_map_location_denied_forever_error',
      LocationErrorType.serviceDisabled =>
        'world_map_location_service_disabled_error',
      LocationErrorType.unknown => 'world_map_location_unknown_error',
    };
  }
}
