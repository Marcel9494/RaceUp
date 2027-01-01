import 'package:flutter/material.dart';

import '../styles/app_colors.dart';

/// Kleines umrandetes Etikett, z. B. für Testdaten oder geplante Funktionen.
class TextBadge extends StatelessWidget {
  final String text;

  const TextBadge({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: AppColors.outline),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 11.0, color: AppColors.mutedText),
      ),
    );
  }
}
