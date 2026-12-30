import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/blocs/activity_route/activity_route_bloc.dart';
import 'package:race_up/blocs/activity_route/activity_route_event.dart';
import 'package:race_up/data/helper_models/geo_position.dart';
import 'package:race_up/data/helper_models/sport.dart';
import 'package:race_up/data/helper_models/user_preview.dart';
import 'package:race_up/data/models/activity.dart';

import '../fakes/fake_activity_repository.dart';

void main() {
  const route = [GeoPosition(latitude: 48.4, longitude: 10.0)];

  Activity createActivity(String id) {
    return Activity(
      id: id,
      user: const UserPreview(id: 'user-1', name: 'Lena'),
      sport: Sport.run,
      startedAt: DateTime(2026, 12, 27, 10, 30),
      duration: const Duration(minutes: 26),
      distanceInMeters: 4800.0,
      route: route,
    );
  }

  late FakeActivityRepository repository;
  late ActivityRouteBloc bloc;

  setUp(() {
    repository = FakeActivityRepository()
      ..activities = [createActivity('run-1'), createActivity('run-2')];
    bloc = ActivityRouteBloc(activityRepository: repository);
  });

  tearDown(() => bloc.close());

  Future<void> load(List<String> ids) async {
    for (final id in ids) {
      bloc.add(LoadActivityRoute(activityId: id));
    }
    await pumpEventQueue();
  }

  test('sammelt die Strecken mehrerer Läufe', () async {
    await load(['run-1', 'run-2', 'run-1']);
    expect(bloc.state.routes, {'run-1': route, 'run-2': route});
    expect(bloc.state.failedIds, isEmpty);
  });

  test('lädt eine Strecke nach einem Fehler erneut', () async {
    repository.isFailing = true;
    await load(['run-1']);
    expect(bloc.state.routes, isEmpty);
    expect(bloc.state.failedIds, {'run-1'});

    repository.isFailing = false;
    await load(['run-1']);
    expect(bloc.state.routes.keys, ['run-1']);
    expect(bloc.state.failedIds, isEmpty);
  });
}
