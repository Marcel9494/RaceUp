import 'package:equatable/equatable.dart';

import '../../data/helper_models/recording/track_point.dart';
import '../../data/helper_models/recording/tracking_notification.dart';

sealed class RunRecordingEvent extends Equatable {
  const RunRecordingEvent();

  @override
  List<Object?> get props => [];
}

/// Sucht das GPS-Signal, damit der Lauf danach ohne Wartezeit starten kann.
final class PrepareRunRecording extends RunRecordingEvent {
  const PrepareRunRecording();
}

/// Startet den Lauf, sobald das GPS-Signal gefunden ist.
final class StartRunRecording extends RunRecordingEvent {
  final TrackingNotification notification;

  const StartRunRecording({required this.notification});

  @override
  List<Object?> get props => [notification];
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
