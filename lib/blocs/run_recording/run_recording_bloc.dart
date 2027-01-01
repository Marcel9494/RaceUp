import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/activity/pace_calculator.dart';
import '../../core/utils/activity/split_calculator.dart';
import '../../core/utils/map/geo_distance.dart';
import '../../core/utils/messages/location_error_message.dart';
import '../../data/helper_models/exceptions/location_request_exception.dart';
import '../../data/helper_models/geo_position.dart';
import '../../data/helper_models/recording/activity_recording.dart';
import '../../data/helper_models/recording/track_point.dart';
import '../../data/helper_models/recording/tracking_notification.dart';
import '../../data/helper_models/sport.dart';
import '../../data/repositories/activity_repository.dart';
import '../../data/repositories/location_repository.dart';
import 'run_recording_event.dart';
import 'run_recording_state.dart';

/// Zeichnet einen Lauf auf und speichert ihn am Ende.
///
/// Gehört zu genau einem Lauf. Wird der Bloc geschlossen, endet auch die
/// Messung der Position.
class RunRecordingBloc extends Bloc<RunRecordingEvent, RunRecordingState> {
  /// Ungenauere Punkte würden die Strecke verfälschen.
  static const double _maxAccuracyInMeters = 30.0;

  /// Kürzere Aufzeichnungen sind kein Lauf, sondern Schwankungen des GPS.
  static const double _minDistanceInMeters = 10.0;

  /// Zeitraum, aus dem die aktuelle Pace berechnet wird.
  static const Duration _currentPaceWindow = Duration(seconds: 30);

  /// Danach gilt der Benutzer ohne neue Position als stehend.
  static const Duration _standingTimeout = Duration(seconds: 15);

  final LocationRepository locationRepository;
  final ActivityRepository activityRepository;
  final DateTime Function() _now;

  StreamSubscription<TrackPoint>? _trackSubscription;
  Timer? _timer;

  DateTime? _startedAt;
  DateTime? _lastPointReceivedAt;
  double _distanceInMeters = 0.0;
  List<GeoPosition> _route = const [];
  List<Duration> _kilometerTimes = const [];
  List<TrackPoint> _recentPoints = const [];

  RunRecordingBloc({
    required this.locationRepository,
    required this.activityRepository,
    DateTime Function() now = DateTime.now,
  }) : _now = now,
       super(const RunRecordingInitial()) {
    on<PrepareRunRecording>(_onPrepare);
    on<StartRunRecording>(_onStart);
    on<TrackPointReceived>(_onTrackPointReceived);
    on<TrackingFailed>(_onTrackingFailed);
    on<RunRecordingTicked>(_onTicked);
    on<FinishRunRecording>(_onFinish);
    on<SaveRunRecording>(_onSave);
  }

  Future<void> _onPrepare(
    PrepareRunRecording event,
    Emitter<RunRecordingState> emit,
  ) async {
    if (state is! RunRecordingInitial && state is! RunRecordingFailure) {
      return;
    }
    emit(const RunRecordingPreparing());
    try {
      await locationRepository.requestPreciseAccess();
    } catch (error, stackTrace) {
      emit(_createFailure(error, stackTrace));
      return;
    }
    // Der Benutzer kann die Seite in der Zwischenzeit verlassen haben.
    if (!emit.isDone) {
      _startTracking();
    }
  }

  Future<void> _onStart(
    StartRunRecording event,
    Emitter<RunRecordingState> emit,
  ) async {
    final currentState = state;
    if (currentState is! RunRecordingReady) {
      return;
    }
    _startedAt = _now();
    _lastPointReceivedAt = _now();
    _distanceInMeters = 0.0;
    _route = [currentState.position];
    _kilometerTimes = const [];
    _recentPoints = const [];
    emit(_createInProgress());
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => add(const RunRecordingTicked()),
    );
    // Ab jetzt läuft die Messung auch bei gesperrtem Bildschirm weiter.
    await _cancelTracking();
    if (!emit.isDone && state is RunRecordingInProgress) {
      _startTracking(notification: event.notification);
    }
  }

  void _onTrackPointReceived(
    TrackPointReceived event,
    Emitter<RunRecordingState> emit,
  ) {
    final point = event.point;
    if (point.accuracyInMeters > _maxAccuracyInMeters) {
      return;
    }
    switch (state) {
      case RunRecordingPreparing() || RunRecordingReady():
        emit(RunRecordingReady(position: point.position));
      case RunRecordingInProgress():
        _addPoint(point);
        emit(_createInProgress());
      default:
        return;
    }
  }

  void _addPoint(TrackPoint point) {
    final previousProgress = _createProgress();
    _lastPointReceivedAt = _now();
    _distanceInMeters += calculateDistance(_route.last, point.position);
    _kilometerTimes = [
      ..._kilometerTimes,
      ...findKilometerTimes(previousProgress, _createProgress()),
    ];
    _route = List.unmodifiable([..._route, point.position]);
    _recentPoints = [
      for (final recentPoint in _recentPoints)
        if (point.recordedAt.difference(recentPoint.recordedAt) <=
            _currentPaceWindow)
          recentPoint,
      point,
    ];
  }

  /// Stand bei der letzten Position.
  RunProgress _createProgress() => (
    distanceInMeters: _distanceInMeters,
    elapsed: _lastPointReceivedAt!.difference(_startedAt!),
  );

  Future<void> _onTrackingFailed(
    TrackingFailed event,
    Emitter<RunRecordingState> emit,
  ) async {
    // Fällt die Ortung während des Laufs aus, geht er danach einfach weiter.
    if (state is! RunRecordingPreparing && state is! RunRecordingReady) {
      return;
    }
    await _stopTracking();
    emit(_createFailure(event.error, StackTrace.current));
  }

  void _onTicked(RunRecordingTicked event, Emitter<RunRecordingState> emit) {
    if (state is RunRecordingInProgress) {
      emit(_createInProgress());
    }
  }

  Future<void> _onFinish(
    FinishRunRecording event,
    Emitter<RunRecordingState> emit,
  ) async {
    if (state is! RunRecordingInProgress) {
      return;
    }
    final recording = _createRecording();
    if (recording.distanceInMeters < _minDistanceInMeters ||
        recording.duration.inSeconds == 0) {
      emit(const RunRecordingFailure(messageKey: 'run_recording_empty_error'));
      await _stopTracking();
      return;
    }
    emit(RunRecordingSaving(recording: recording));
    await _stopTracking();
    await _save(recording, emit);
  }

  Future<void> _onSave(
    SaveRunRecording event,
    Emitter<RunRecordingState> emit,
  ) async {
    final currentState = state;
    if (currentState is RunRecordingSaveFailure) {
      final recording = currentState.recording!;
      emit(RunRecordingSaving(recording: recording));
      await _save(recording, emit);
    }
  }

  Future<void> _save(
    ActivityRecording recording,
    Emitter<RunRecordingState> emit,
  ) async {
    try {
      await activityRepository.saveActivity(recording);
      emit(RunRecordingSaved(recording: recording));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(RunRecordingSaveFailure(recording: recording));
    }
  }

  RunRecordingInProgress _createInProgress() {
    final isStanding =
        _now().difference(_lastPointReceivedAt!) > _standingTimeout;
    return RunRecordingInProgress(
      recording: _createRecording(),
      currentPace: isStanding ? null : calculateCurrentPace(_recentPoints),
    );
  }

  ActivityRecording _createRecording() {
    final startedAt = _startedAt!;
    return ActivityRecording(
      sport: Sport.run,
      startedAt: startedAt,
      duration: Duration(seconds: _now().difference(startedAt).inSeconds),
      distanceInMeters: _distanceInMeters,
      route: _route,
      kilometerTimes: _kilometerTimes,
    );
  }

  RunRecordingFailure _createFailure(Object error, StackTrace stackTrace) {
    if (error is LocationRequestException) {
      return RunRecordingFailure(
        messageKey: locationErrorMessageKey(error.type),
      );
    }
    addError(error, stackTrace);
    return RunRecordingFailure(
      messageKey: locationErrorMessageKey(LocationErrorType.unknown),
    );
  }

  void _startTracking({TrackingNotification? notification}) {
    _trackSubscription = locationRepository
        .watchTrackPoints(notification: notification)
        .listen(
          (point) => add(TrackPointReceived(point: point)),
          onError: (Object error) => add(TrackingFailed(error: error)),
        );
  }

  Future<void> _stopTracking() async {
    _timer?.cancel();
    _timer = null;
    await _cancelTracking();
  }

  Future<void> _cancelTracking() async {
    final trackSubscription = _trackSubscription;
    _trackSubscription = null;
    await trackSubscription?.cancel();
  }

  @override
  Future<void> close() async {
    await _stopTracking();
    return super.close();
  }
}
