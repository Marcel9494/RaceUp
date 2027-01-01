import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';

/// Lässt den Benutzer eine von mehreren Möglichkeiten auswählen.
///
/// Gibt `null` zurück, wenn er den Dialog ohne Auswahl schließt.
Future<T?> showSelectionDialog<T>(
  BuildContext context, {
  required String title,
  required Map<T, String> options,
  required T selected,
}) {
  return showDialog<T>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(title),
      contentPadding: const EdgeInsets.fromLTRB(8.0, 12.0, 8.0, 16.0),
      children: [
        for (final MapEntry(key: value, value: label) in options.entries)
          ListTile(
            title: Text(label),
            selected: value == selected,
            trailing: value == selected
                ? const Icon(Icons.check_rounded, color: AppColors.accent)
                : null,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            onTap: () => Navigator.of(context).pop(value),
          ),
      ],
    ),
  );
}
