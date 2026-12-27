import 'package:equatable/equatable.dart';

import '../../data/helper_models/run_recording.dart';

sealed class RunRecordingState extends Equatable {
  /// `null`, solange noch keine Position gemessen wurde.
  final RunRecording? recording;

  const RunRecordingState({this.recording});

  @override
  List<Object?> get props => [recording];
}

final class RunRecordingInitial extends RunRecordingState {
  const RunRecordingInitial();
}

/// Das GPS-Signal wird gesucht.
final class RunRecordingStarting extends RunRecordingState {
  const RunRecordingStarting();
}

final class RunRecordingInProgress extends RunRecordingState {
  /// `null`, wenn der Benutzer steht oder gerade erst losgelaufen ist.
  final Duration? currentPace;

  const RunRecordingInProgress({
    required RunRecording super.recording,
    this.currentPace,
  });

  @override
  List<Object?> get props => [recording, currentPace];
}

/// Der Lauf ist beendet und wird gespeichert.
final class RunRecordingSaving extends RunRecordingState {
  const RunRecordingSaving({required RunRecording super.recording});
}

final class RunRecordingSaved extends RunRecordingState {
  const RunRecordingSaved({required RunRecording super.recording});
}

/// Der Lauf ist beendet, konnte aber nicht gespeichert werden.
final class RunRecordingSaveFailure extends RunRecordingState {
  const RunRecordingSaveFailure({required RunRecording super.recording});
}

/// Es gibt keinen Lauf, z. B. weil der Zugriff auf den Standort fehlt.
final class RunRecordingFailure extends RunRecordingState {
  /// Übersetzungsschlüssel der Fehlermeldung.
  final String messageKey;

  const RunRecordingFailure({required this.messageKey});

  @override
  List<Object?> get props => [recording, messageKey];
}
