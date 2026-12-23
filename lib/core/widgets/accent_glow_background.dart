import 'package:flutter/material.dart';

import '../styles/app_colors.dart';

/// Dezenter Farbverlauf in der Signalfarbe am oberen Bildschirmrand.
///
/// Muss als Kind eines [Stack] verwendet werden.
class AccentGlowBackground extends StatelessWidget {
  const AccentGlowBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: -220.0,
      left: -120.0,
      right: -120.0,
      height: 520.0,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [
                AppColors.accent.withValues(alpha: 0.16),
                AppColors.accent.withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
