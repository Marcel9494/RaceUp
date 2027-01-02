import 'package:flutter/material.dart';

import '../../../../../core/consts/layout_consts.dart';
import '../../../../../core/styles/app_colors.dart';

/// Eine Möglichkeit, die der Benutzer auswählen kann.
typedef SelectionOption<T> = ({T value, String title, Widget leading});

/// Lässt den Benutzer am unteren Bildschirmrand eine von mehreren Möglichkeiten
/// auswählen.
///
/// Gibt `null` zurück, wenn er sie ohne Auswahl schließt.
Future<T?> showSelectionBottomSheet<T>(
  BuildContext context, {
  required String title,
  required List<SelectionOption<T>> options,
  required T selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context, title),
            const SizedBox(height: 8.0),
            for (final (index, option) in options.indexed) ...[
              if (index > 0)
                const Divider(
                  height: 1.0,
                  indent: contentPadding,
                  endIndent: contentPadding,
                  color: AppColors.outline,
                ),
              _buildOption(
                context,
                option,
                isSelected: option.value == selected,
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

Widget _buildHeader(BuildContext context, String title) {
  return Padding(
    padding: const EdgeInsets.only(left: contentPadding, right: 8.0),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 22.0, fontWeight: FontWeight.w800),
          ),
        ),
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(Icons.close_rounded, size: 28.0),
        ),
      ],
    ),
  );
}

Widget _buildOption<T>(
  BuildContext context,
  SelectionOption<T> option, {
  required bool isSelected,
}) {
  return ListTile(
    contentPadding: const EdgeInsets.symmetric(
      horizontal: contentPadding,
      vertical: 6.0,
    ),
    leading: option.leading,
    title: Text(option.title, style: const TextStyle(fontSize: 18.0)),
    trailing: isSelected
        ? const Icon(Icons.check_rounded, color: AppColors.accent)
        : const Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
    onTap: () => Navigator.of(context).pop(option.value),
  );
}
