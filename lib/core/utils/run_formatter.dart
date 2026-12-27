/// Formatiert eine Dauer, z. B. 26:24 oder 1:05:09.
String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  final seconds = _twoDigits(duration.inSeconds.remainder(60));
  return hours == 0
      ? '$minutes:$seconds'
      : '$hours:${_twoDigits(minutes)}:$seconds';
}

/// Formatiert die Pace in Minuten pro Kilometer, z. B. 5:30.
String formatPace(Duration duration, double distanceInMeters) {
  if (distanceInMeters <= 0.0) {
    return '-';
  }
  return formatDuration(
    Duration(seconds: (duration.inSeconds * 1000.0 / distanceInMeters).round()),
  );
}

String _twoDigits(int value) => value.toString().padLeft(2, '0');
