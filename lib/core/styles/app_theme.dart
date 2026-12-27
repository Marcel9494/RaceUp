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
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0.0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20.0,
          fontWeight: FontWeight.w800,
          color: AppColors.text,
        ),
      ),
      bottomAppBarTheme: const BottomAppBarThemeData(
        color: AppColors.background,
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: AppColors.background,
      ),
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
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        labelStyle: const TextStyle(color: AppColors.mutedText),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.error)
                ? AppColors.error
                : states.contains(WidgetState.focused)
                ? AppColors.accent
                : AppColors.mutedText,
          ),
        ),
        prefixIconColor: AppColors.mutedText,
        suffixIconColor: AppColors.mutedText,
        errorMaxLines: 2,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.outline),
          borderRadius: BorderRadius.circular(12.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.accent),
          borderRadius: BorderRadius.circular(12.0),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.accent,
        selectionColor: AppColors.accent.withValues(alpha: 0.3),
        selectionHandleColor: AppColors.accent,
      ),
      dialogTheme: const DialogThemeData(backgroundColor: AppColors.surface),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.accent),
      ),
    );
  }
}
