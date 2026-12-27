import 'package:equatable/equatable.dart';

import '../../data/helper_models/track_point.dart';

sealed class RunRecordingEvent extends Equatable {
  const RunRecordingEvent();

  @override
  List<Object?> get props => [];
}

/// Sucht das GPS-Signal und beginnt danach mit der Aufzeichnung.
final class StartRunRecording extends RunRecordingEvent {
  /// Texte der Benachrichtigung, die Android während des Laufs anzeigt.
  final String notificationTitle;
  final String notificationText;

  const StartRunRecording({
    required this.notificationTitle,
    required this.notificationText,
  });

  @override
  List<Object?> get props => [notificationTitle, notificationText];
}

/// Das Gerät hat eine neue Position gemessen.
final class TrackPointReceived extends RunRecordingEvent {
  final TrackPoint point;

  const TrackPointReceived({required this.point});

  @override
  List<Object?> get props => [point];
}

/// Die Messung der Position hat einen Fehler gemeldet.
final class TrackingFailed extends RunRecordingEvent {
  final Object error;

  const TrackingFailed({required this.error});

  @override
  List<Object?> get props => [error];
}

/// Während der Aufzeichnung ist eine weitere Sekunde vergangen.
final class RunRecordingTicked extends RunRecordingEvent {
  const RunRecordingTicked();
}

/// Beendet den Lauf und speichert ihn.
final class FinishRunRecording extends RunRecordingEvent {
  const FinishRunRecording();
}

/// Wiederholt das Speichern nach einem Fehler.
final class SaveRunRecording extends RunRecordingEvent {
  const SaveRunRecording();
}
