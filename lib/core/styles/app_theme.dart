import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Zentrales Design der App. Die App wird immer im dunklen Modus angezeigt.
abstract final class AppTheme {
  static ThemeData get dark {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.accent,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.accent,
          onPrimary: AppColors.onAccent,
          surface: AppColors.background,
          onSurface: AppColors.text,
          onSurfaceVariant: AppColors.mutedText,
          outline: AppColors.outline,
          error: AppColors.error,
        );

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      filledButtonTheme: FilledButtonThemeData(
        // Dezent getönte Fläche, Schrift und feiner Rahmen in der Signalfarbe.
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent.withValues(alpha: 0.12),
          foregroundColor: AppColors.accent,
          minimumSize: const Size.fromHeight(48.0),
          textStyle: const TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
          ),
          side: BorderSide(color: AppColors.accent.withValues(alpha: 0.35)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.accent),
      ),
    );
  }
}
