import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/blocs/activity_detail/activity_detail_bloc.dart';
import 'package:race_up/blocs/activity_detail/activity_detail_event.dart';
import 'package:race_up/blocs/activity_detail/activity_detail_state.dart';
import 'package:race_up/data/helper_models/activity_link.dart';
import 'package:race_up/data/helper_models/geo_position.dart';
import 'package:race_up/data/helper_models/sport.dart';
import 'package:race_up/data/helper_models/user_preview.dart';
import 'package:race_up/data/models/activity.dart';

import '../fakes/fake_activity_repository.dart';

void main() {
  final activity = Activity(
    id: 'activity-1',
    user: const UserPreview(id: 'user-1', name: 'Lena'),
    sport: Sport.run,
    startedAt: DateTime(2026, 12, 27, 10, 30),
    duration: const Duration(minutes: 26),
    distanceInMeters: 4800.0,
    route: const [GeoPosition(latitude: 48.4, longitude: 10.0)],
  );

  late FakeActivityRepository repository;

  setUp(() => repository = FakeActivityRepository());

  Future<ActivityDetailState> load(ActivityLink link) async {
    final bloc = ActivityDetailBloc(activityRepository: repository);
    addTearDown(bloc.close);
    bloc.add(LoadActivityDetail(link: link));
    return bloc.stream.firstWhere((state) => state is! ActivityDetailLoading);
  }

  test('lädt eine Aktivität über ihre ID', () async {
    repository.activities = [activity];
    expect(
      await load(const ActivityLink(id: 'activity-1')),
      ActivityDetailLoaded(activity: activity),
    );
  });

  test('nutzt eine schon geladene Aktivität', () async {
    repository.isFailing = true;
    expect(
      await load(ActivityLink.loaded(activity)),
      ActivityDetailLoaded(activity: activity),
    );
  });

  test('meldet einen Fehler beim Laden', () async {
    repository.isFailing = true;
    expect(
      await load(const ActivityLink(id: 'activity-1')),
      const ActivityDetailFailure(),
    );
  });
}
