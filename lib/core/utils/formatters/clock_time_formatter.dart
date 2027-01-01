import 'package:flutter/material.dart';

/// Formatiert die Uhrzeit wie auf dem Gerät eingestellt, z. B. 10:30.
String formatClockTime(BuildContext context, DateTime time) {
  return MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay.fromDateTime(time),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
}
