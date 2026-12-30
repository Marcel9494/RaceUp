import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';

/// Überschrift in einer Karte der Statistik.
class CardHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  /// Für Karten über die ganze Breite.
  final bool isLarge;

  const CardHeader({
    super.key,
    required this.icon,
    required this.title,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: isLarge ? 24.0 : 18.0, color: AppColors.accent),
        const SizedBox(width: 8.0),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: isLarge ? 17.0 : 13.0,
              fontWeight: isLarge ? FontWeight.w700 : FontWeight.w600,
              color: isLarge ? AppColors.text : AppColors.mutedText,
            ),
          ),
        ),
      ],
    );
  }
}
