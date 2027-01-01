import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';

/// Fragt nach, bevor das Konto endgültig gelöscht wird.
///
/// Der Benutzer muss dafür ein Wort eintippen, damit es nicht aus Versehen
/// passiert. Gibt beim Bestätigen `true` zurück.
class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({super.key});

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final TextEditingController _wordController = TextEditingController();

  @override
  void dispose() {
    _wordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final word = t.translate('settings_delete_account_word');

    return AlertDialog(
      icon: const Icon(
        Icons.warning_rounded,
        size: 36.0,
        color: AppColors.error,
      ),
      title: Text(t.translate('settings_delete_account_title')),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.translate('settings_delete_account_description')),
          const SizedBox(height: 16.0),
          Text(
            t
                .translate('settings_delete_account_instruction')
                .replaceAll('{word}', word),
            style: const TextStyle(color: AppColors.mutedText),
          ),
          const SizedBox(height: 8.0),
          TextField(
            controller: _wordController,
            autocorrect: false,
            enableSuggestions: false,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(hintText: word),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(foregroundColor: AppColors.mutedText),
          child: Text(t.translate('settings_cancel')),
        ),
        ValueListenableBuilder(
          valueListenable: _wordController,
          builder: (context, value, child) => TextButton(
            onPressed: value.text.trim().toUpperCase() == word
                ? () => Navigator.of(context).pop(true)
                : null,
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(t.translate('settings_delete_account_button')),
          ),
        ),
      ],
    );
  }
}
