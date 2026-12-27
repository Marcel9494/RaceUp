import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/blocs/run/run_bloc.dart';
import 'package:race_up/blocs/run/run_event.dart';
import 'package:race_up/blocs/run/run_state.dart';
import 'package:race_up/data/helper_models/geo_position.dart';
import 'package:race_up/data/models/run.dart';
import 'package:race_up/data/repositories/run_repository.dart';

class _FailingRunRepository implements RunRepository {
  @override
  Future<List<Run>> loadRuns({required GeoPosition center}) async {
    throw Exception('Laden fehlgeschlagen');
  }
}

void main() {
  const center = GeoPosition(latitude: 48.4, longitude: 10.0);

  Future<RunState> loadRuns(RunRepository repository) async {
    final bloc = RunBloc(runRepository: repository);
    addTearDown(bloc.close);
    bloc.add(const LoadRuns(center: center));
    return bloc.stream.firstWhere((state) => state is! RunLoading);
  }

  test('lädt den Testlauf in der Nähe als Rundlauf', () async {
    final state = await loadRuns(RunRepository());

    final run = (state as RunLoaded).runs.single;
    expect(run.route.first.latitude, closeTo(center.latitude, 0.001));
    expect(run.route.first.longitude, closeTo(center.longitude, 0.001));
    expect(run.route.last.latitude, closeTo(run.route.first.latitude, 1e-9));
    expect(run.route.last.longitude, closeTo(run.route.first.longitude, 1e-9));
  });

  test('meldet einen Fehler beim Laden', () async {
    expect(await loadRuns(_FailingRunRepository()), const RunFailure());
  });
}
