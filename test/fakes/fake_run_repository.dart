import 'package:race_up/data/helper_models/geo_position.dart';
import 'package:race_up/data/helper_models/run_recording.dart';
import 'package:race_up/data/models/run.dart';
import 'package:race_up/data/repositories/run_repository.dart';

/// Hält die Läufe im Speicher statt in Supabase.
class FakeRunRepository implements RunRepository {
  List<Run> runs = [];
  final List<RunRecording> savedRecordings = [];
  bool isFailing = false;

  @override
  Future<List<Run>> loadRuns({required GeoPosition center}) async {
    _throwIfFailing();
    return runs;
  }

  @override
  Future<void> saveRun(RunRecording recording) async {
    _throwIfFailing();
    savedRecordings.add(recording);
  }

  void _throwIfFailing() {
    if (isFailing) {
      throw Exception('Keine Verbindung');
    }
  }
}
