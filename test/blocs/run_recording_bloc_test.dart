import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/blocs/run_recording/run_recording_bloc.dart';
import 'package:race_up/blocs/run_recording/run_recording_event.dart';
import 'package:race_up/blocs/run_recording/run_recording_state.dart';
import 'package:race_up/data/helper_models/exceptions/location_request_exception.dart';
import 'package:race_up/data/helper_models/geo_position.dart';
import 'package:race_up/data/helper_models/recording/track_point.dart';
import 'package:race_up/data/helper_models/recording/tracking_notification.dart';
import 'package:race_up/data/helper_models/sport.dart';

import '../fakes/fake_activity_repository.dart';
import '../fakes/fake_location_repository.dart';

void main() {
  /// Etwa 11 Meter nach Norden.
  const latitudeStep = 0.0001;
  const notification = TrackingNotification(title: 'Titel', text: 'Text');

  late FakeLocationRepository locationRepository;
  late FakeActivityRepository activityRepository;
  late RunRecordingBloc bloc;
  late DateTime now;

  setUp(() {
    now = DateTime.utc(2026, 12, 27, 10);
    locationRepository = FakeLocationRepository();
    activityRepository = FakeActivityRepository();
    bloc = RunRecordingBloc(
      locationRepository: locationRepository,
      activityRepository: activityRepository,
      now: () => now,
    );
  });

  tearDown(() => bloc.close());

  Future<void> addEvent(RunRecordingEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  Future<void> prepare() => addEvent(const PrepareRunRecording());

  Future<void> start() =>
      addEvent(const StartRunRecording(notification: notification));

  /// Meldet eine Position, die [step] Schritte vom Start entfernt ist.
  Future<void> addPoint(int step, {double accuracy = 5.0}) async {
    locationRepository.trackPoints.add(
      TrackPoint(
        position: GeoPosition(
          latitude: 48.4 + step * latitudeStep,
          longitude: 10.0,
        ),
        recordedAt: now,
        accuracyInMeters: accuracy,
      ),
    );
    await pumpEventQueue();
  }

  /// Läuft 10 Schritte (etwa 111 Meter) in 40 Sekunden.
  Future<void> run() async {
    await prepare();
    await addPoint(0);
    await start();
    for (var step = 1; step <= 10; step++) {
      now = now.add(const Duration(seconds: 4));
      await addPoint(step);
    }
  }

  test('ist erst mit einer genauen Position bereit', () async {
    await prepare();
    expect(bloc.state, const RunRecordingPreparing());

    await addPoint(0, accuracy: 80.0);
    expect(bloc.state, const RunRecordingPreparing());

    await addPoint(0);
    expect(bloc.state, isA<RunRecordingReady>());
    expect(locationRepository.notification, isNull);
  });

  test('startet erst, wenn der Benutzer den Lauf startet', () async {
    await prepare();
    await addPoint(0);
    now = now.add(const Duration(minutes: 5));
    await addPoint(3);
    expect(bloc.state, isA<RunRecordingReady>());

    await start();
    final recording = bloc.state.recording!;
    expect(recording.startedAt, now);
    expect(recording.duration, Duration.zero);
    expect(recording.distanceInMeters, 0.0);
    expect(recording.route, hasLength(1));
    expect(locationRepository.notification, notification);
  });

  test('startet nicht ohne GPS-Signal', () async {
    await prepare();
    await start();
    expect(bloc.state, const RunRecordingPreparing());
  });

  test('misst Distanz, Zeit und aktuelle Pace', () async {
    await run();

    final state = bloc.state as RunRecordingInProgress;
    expect(state.recording!.distanceInMeters, closeTo(111.2, 0.5));
    expect(state.recording!.duration, const Duration(seconds: 40));
    expect(state.recording!.route, hasLength(11));
    // 11,1 Meter in 4 Sekunden entsprechen 6:00 pro Kilometer.
    expect(state.currentPace!.inSeconds, closeTo(360, 2));
  });

  test('zählt im Stehen die Zeit weiter, aber ohne Pace', () async {
    await run();
    now = now.add(const Duration(seconds: 20));
    await addEvent(const RunRecordingTicked());

    final state = bloc.state as RunRecordingInProgress;
    expect(state.recording!.duration, const Duration(seconds: 60));
    expect(state.currentPace, isNull);
  });

  test('läuft weiter, wenn die Ortung kurz ausfällt', () async {
    await run();
    locationRepository.trackPoints.addError(
      const LocationRequestException(LocationErrorType.serviceDisabled),
    );
    await pumpEventQueue();
    await addPoint(11);

    expect(bloc.state.recording!.route, hasLength(12));
  });

  test('speichert den Lauf und beendet die Messung', () async {
    await run();
    await addEvent(const FinishRunRecording());

    final recording = activityRepository.savedRecordings.single;
    expect(bloc.state, RunRecordingSaved(recording: recording));
    expect(recording.sport, Sport.run);
    expect(recording.duration, const Duration(seconds: 40));
    expect(locationRepository.trackPoints.hasListener, isFalse);
  });

  test('behält den Lauf, bis das Speichern gelingt', () async {
    activityRepository.isFailing = true;
    await run();
    await addEvent(const FinishRunRecording());
    final state = bloc.state;
    expect(state, isA<RunRecordingSaveFailure>());

    activityRepository.isFailing = false;
    await addEvent(const SaveRunRecording());
    expect(bloc.state, isA<RunRecordingSaved>());
    expect(activityRepository.savedRecordings.single, state.recording);
  });

  test('misst die Zeit bei jedem vollen Kilometer', () async {
    await prepare();
    await addPoint(0);
    await start();
    // Jeder Abschnitt ist etwa 556 Meter lang und dauert 3 Minuten.
    for (var section = 1; section <= 4; section++) {
      now = now.add(const Duration(minutes: 3));
      await addPoint(section * 50);
    }
    await addEvent(const FinishRunRecording());

    final recording = activityRepository.savedRecordings.single;
    expect(recording.distanceInMeters, closeTo(2224.0, 1.0));
    expect(recording.kilometerTimes, hasLength(2));
    // Bei gleichmäßigem Tempo sind es 5:24 pro Kilometer.
    expect(recording.kilometerTimes.first.inSeconds, closeTo(324, 1));
    expect(recording.kilometerTimes.last.inSeconds, closeTo(648, 1));
  });

  test('speichert keinen Lauf ohne Strecke', () async {
    await prepare();
    await addPoint(0);
    await start();
    now = now.add(const Duration(seconds: 10));
    await addEvent(const FinishRunRecording());

    expect(
      bloc.state,
      const RunRecordingFailure(messageKey: 'run_recording_empty_error'),
    );
    expect(activityRepository.savedRecordings, isEmpty);

    // Danach lässt sich ein neuer Lauf starten.
    await run();
    expect(bloc.state.recording!.duration, const Duration(seconds: 40));
  });

  test('meldet einen fehlenden genauen Standort', () async {
    locationRepository.accessError = LocationErrorType.accessImprecise;
    await prepare();

    expect(
      bloc.state,
      const RunRecordingFailure(messageKey: 'location_imprecise_error'),
    );
  });

  test('beendet die Messung, wenn die Seite geschlossen wird', () async {
    await run();
    await bloc.close();
    expect(locationRepository.trackPoints.hasListener, isFalse);
  });
}
