/// Formatiert eine Dauer, z. B. 26:24 oder 1:05:09.
String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  final seconds = _twoDigits(duration.inSeconds.remainder(60));
  return hours == 0
      ? '$minutes:$seconds'
      : '$hours:${_twoDigits(minutes)}:$seconds';
}

/// Formatiert die Zeit pro Kilometer, z. B. 5:30.
String formatPace(Duration? pace) => pace == null ? '-' : formatDuration(pace);

/// Übersetzungsschlüssel für den Titel eines Laufs, je nach Tageszeit.
String runTitleKey(DateTime startedAt) {
  return switch (startedAt.hour) {
    >= 5 && < 11 => 'run_title_morning',
    >= 11 && < 14 => 'run_title_midday',
    >= 14 && < 18 => 'run_title_afternoon',
    >= 18 && < 22 => 'run_title_evening',
    _ => 'run_title_night',
  };
}

String _twoDigits(int value) => value.toString().padLeft(2, '0');
