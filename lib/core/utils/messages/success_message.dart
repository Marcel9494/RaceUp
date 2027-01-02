import 'package:flutter/material.dart';

import '../../widgets/success_banner.dart';

OverlayEntry? _currentEntry;

/// Zeigt eine Erfolgsmeldung am oberen Bildschirmrand.
///
/// Sie liegt über allen Seiten und bleibt daher sichtbar, wenn sich die
/// aktuelle Seite schließt. Eine noch sichtbare Meldung wird ersetzt.
void showSuccessMessage(BuildContext context, {required String message}) {
  // Eine ältere Fehlermeldung würde dem Erfolg widersprechen.
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  _removeEntry(_currentEntry);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    // Ohne festen Platz würde die Meldung den ganzen Bildschirm sperren.
    builder: (context) => Positioned(
      top: 0.0,
      left: 0.0,
      right: 0.0,
      child: SuccessBanner(
        message: message,
        onDismissed: () => _removeEntry(entry),
      ),
    ),
  );
  _currentEntry = entry;
  Overlay.of(context, rootOverlay: true).insert(entry);
}

void _removeEntry(OverlayEntry? entry) {
  if (entry == null || entry != _currentEntry) {
    return;
  }
  _currentEntry = null;
  entry
    ..remove()
    ..dispose();
}
