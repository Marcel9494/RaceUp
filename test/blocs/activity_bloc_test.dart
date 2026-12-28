import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/blocs/activity/activity_bloc.dart';
import 'package:race_up/blocs/activity/activity_event.dart';
import 'package:race_up/blocs/activity/activity_state.dart';
import 'package:race_up/data/helper_models/sport.dart';
import 'package:race_up/data/helper_models/user_preview.dart';
import 'package:race_up/data/models/activity.dart';

import '../fakes/fake_activity_repository.dart';
import '../fakes/fake_location_repository.dart';

void main() {
  late FakeActivityRepository repository;

  setUp(() => repository = FakeActivityRepository());

  Future<ActivityState> loadActivities() async {
    final bloc = ActivityBloc(activityRepository: repository);
    addTearDown(bloc.close);
    bloc.add(const LoadActivities(center: FakeLocationRepository.position));
    return bloc.stream.firstWhere((state) => state is! ActivityLoading);
  }

  test('lädt die Aktivitäten', () async {
    repository.activities = [
      Activity(
        id: 'activity-1',
        user: const UserPreview(id: 'user-1', name: 'Lena'),
        sport: Sport.run,
        startedAt: DateTime(2026, 12, 27, 10, 30),
        duration: const Duration(minutes: 26),
        distanceInMeters: 4800.0,
        route: const [FakeLocationRepository.position],
      ),
    ];
    expect(
      await loadActivities(),
      ActivityLoaded(activities: repository.activities),
    );
  });

  test('meldet einen Fehler beim Laden', () async {
    repository.isFailing = true;
    expect(await loadActivities(), const ActivityFailure());
  });
}
