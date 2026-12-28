import 'package:equatable/equatable.dart';

import '../../data/helper_models/geo_position.dart';
import '../../data/helper_models/recording/activity_recording.dart';

sealed class RunRecordingState extends Equatable {
  /// `null`, solange der Lauf noch nicht gestartet ist.
  final ActivityRecording? recording;

  const RunRecordingState({this.recording});

  /// Punkte, die auf der Karte zu sehen sind.
  List<GeoPosition> get route => recording?.route ?? const [];

  @override
  List<Object?> get props => [recording];
}

final class RunRecordingInitial extends RunRecordingState {
  const RunRecordingInitial();
}

/// Das GPS-Signal wird gesucht.
final class RunRecordingPreparing extends RunRecordingState {
  const RunRecordingPreparing();
}

/// Das GPS-Signal ist gefunden und der Lauf kann starten.
final class RunRecordingReady extends RunRecordingState {
  final GeoPosition position;

  const RunRecordingReady({required this.position});

  @override
  List<GeoPosition> get route => [position];

  @override
  List<Object?> get props => [recording, position];
}

final class RunRecordingInProgress extends RunRecordingState {
  /// `null`, wenn der Benutzer steht oder gerade erst losläuft.
  final Duration? currentPace;

  const RunRecordingInProgress({
    required ActivityRecording super.recording,
    this.currentPace,
  });

  @override
  List<Object?> get props => [recording, currentPace];
}

/// Der Lauf ist beendet und wird gespeichert.
final class RunRecordingSaving extends RunRecordingState {
  const RunRecordingSaving({required ActivityRecording super.recording});
}

final class RunRecordingSaved extends RunRecordingState {
  const RunRecordingSaved({required ActivityRecording super.recording});
}

/// Der Lauf ist beendet, konnte aber nicht gespeichert werden.
final class RunRecordingSaveFailure extends RunRecordingState {
  const RunRecordingSaveFailure({required ActivityRecording super.recording});
}

/// Es gibt keinen Lauf, z. B. weil der Zugriff auf den Standort fehlt.
final class RunRecordingFailure extends RunRecordingState {
  /// Übersetzungsschlüssel der Fehlermeldung.
  final String messageKey;

  const RunRecordingFailure({required this.messageKey});

  @override
  List<Object?> get props => [recording, messageKey];
}
