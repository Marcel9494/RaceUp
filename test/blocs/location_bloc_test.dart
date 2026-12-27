import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/blocs/location/location_bloc.dart';
import 'package:race_up/blocs/location/location_event.dart';
import 'package:race_up/blocs/location/location_state.dart';
import 'package:race_up/data/helper_models/location_request_exception.dart';

import '../fakes/fake_location_repository.dart';

void main() {
  late FakeLocationRepository repository;
  late LocationBloc bloc;

  setUp(() {
    repository = FakeLocationRepository();
    bloc = LocationBloc(locationRepository: repository);
  });

  tearDown(() => bloc.close());

  Future<void> expectStates(
    LocationEvent event,
    List<LocationState> states,
  ) async {
    final expectation = expectLater(bloc.stream, emitsInOrder(states));
    bloc.add(event);
    await expectation;
  }

  test('beginnt beim Standort, wenn der Zugriff erlaubt ist', () async {
    await expectStates(const LocationAccessRequested(), const [
      LocationLoading(hasAccess: false),
      LocationLoading(hasAccess: true),
      LocationLoaded(position: FakeLocationRepository.position),
    ]);
  });

  test('meldet beim Öffnen der Karte keinen Fehler ohne Zugriff', () async {
    repository.accessError = LocationErrorType.accessDenied;
    await expectStates(const LocationAccessRequested(), const [
      LocationLoading(hasAccess: false),
      LocationInitial(),
    ]);
  });

  test('ermittelt die aktuelle Position', () async {
    await expectStates(const CurrentPositionRequested(), const [
      LocationLoading(hasAccess: false),
      LocationLoading(hasAccess: true),
      LocationLoaded(position: FakeLocationRepository.position),
    ]);
  });

  test('meldet einen abgelehnten Zugriff', () async {
    repository.accessError = LocationErrorType.accessDeniedForever;
    await expectStates(const CurrentPositionRequested(), const [
      LocationLoading(hasAccess: false),
      LocationFailure(
        hasAccess: false,
        messageKey: 'world_map_location_denied_forever_error',
      ),
    ]);
  });

  test('meldet ausgeschaltete Standortdienste', () async {
    repository.positionError = LocationErrorType.serviceDisabled;
    await expectStates(const CurrentPositionRequested(), const [
      LocationLoading(hasAccess: false),
      LocationLoading(hasAccess: true),
      LocationFailure(
        hasAccess: true,
        messageKey: 'world_map_location_service_disabled_error',
      ),
    ]);
  });
}
