import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';

/// Karte mit Farbverlauf und Rahmen in der Signalfarbe für die wichtigsten
/// Inhalte des Profils.
class HighlightCard extends StatelessWidget {
  static const double _borderRadius = 16.0;

  /// Macht die ganze Karte antippbar, wenn gesetzt.
  final VoidCallback? onTap;
  final Widget child;

  const HighlightCard({super.key, this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_borderRadius),
        side: BorderSide(color: AppColors.accent.withValues(alpha: 0.4)),
      ),
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.accent.withValues(alpha: 0.18),
              AppColors.accent.withValues(alpha: 0.03),
            ],
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(16.0), child: child),
        ),
      ),
    );
  }
}
