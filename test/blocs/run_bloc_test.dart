import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/blocs/run/run_bloc.dart';
import 'package:race_up/blocs/run/run_event.dart';
import 'package:race_up/blocs/run/run_state.dart';
import 'package:race_up/data/helper_models/user_preview.dart';
import 'package:race_up/data/models/run.dart';

import '../fakes/fake_location_repository.dart';
import '../fakes/fake_run_repository.dart';

void main() {
  late FakeRunRepository repository;

  setUp(() => repository = FakeRunRepository());

  Future<RunState> loadRuns() async {
    final bloc = RunBloc(runRepository: repository);
    addTearDown(bloc.close);
    bloc.add(const LoadRuns(center: FakeLocationRepository.position));
    return bloc.stream.firstWhere((state) => state is! RunLoading);
  }

  test('lädt die Läufe', () async {
    repository.runs = [
      Run(
        id: 'run-1',
        user: const UserPreview(id: 'user-1', name: 'Lena'),
        startedAt: DateTime(2026, 12, 27, 10, 30),
        duration: const Duration(minutes: 26),
        distanceInMeters: 4800.0,
        route: const [FakeLocationRepository.position],
      ),
    ];
    expect(await loadRuns(), RunLoaded(runs: repository.runs));
  });

  test('meldet einen Fehler beim Laden', () async {
    repository.isFailing = true;
    expect(await loadRuns(), const RunFailure());
  });
}
