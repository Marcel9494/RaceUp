import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';

/// Abgerundete Fläche, auf der die Inhalte der Profilseite liegen.
class ProfileSurface extends StatelessWidget {
  final EdgeInsetsGeometry padding;
  final Widget child;

  const ProfileSurface({
    super.key,
    this.padding = const EdgeInsets.all(16.0),
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.outline),
      ),
      child: child,
    );
  }
}
