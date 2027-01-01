import 'package:flutter/material.dart';

import '../styles/app_colors.dart';

/// Abgerundete Fläche für zusammengehörige Inhalte.
class SurfaceCard extends StatelessWidget {
  static const double _borderRadius = 16.0;

  /// Macht die ganze Fläche antippbar, wenn gesetzt.
  final VoidCallback? onTap;
  final Widget child;

  const SurfaceCard({super.key, this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_borderRadius),
        side: const BorderSide(color: AppColors.outline),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(16.0), child: child),
      ),
    );
  }
}
