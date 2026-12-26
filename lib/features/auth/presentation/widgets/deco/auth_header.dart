import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';

/// Kopfbereich der Authentifizierungsseiten mit Icon, Titel und Untertitel.
class AuthHeader extends StatelessWidget {
  static const double _iconSize = 72.0;

  final IconData icon;
  final String title;
  final String subtitle;

  const AuthHeader({
    super.key,
    this.icon = Icons.directions_run_rounded,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: _iconSize,
          height: _iconSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.accent.withValues(alpha: 0.14),
          ),
          child: Icon(
            icon,
            size: _iconSize * 0.55,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(height: 16.0),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 26.0,
            height: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8.0),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15.0,
            height: 1.4,
            color: AppColors.mutedText,
          ),
        ),
      ],
    );
  }
}
