import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';

/// Überschrift in einer Karte der Statistik.
class CardHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const CardHeader({super.key, required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18.0, color: AppColors.accent),
        const SizedBox(width: 8.0),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.0,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedText,
            ),
          ),
        ),
      ],
    );
  }
}
