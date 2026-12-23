import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/styles/app_colors.dart';

/// Eine Onboarding-Seite: Animation oben, darunter Titel und Beschreibung.
///
/// Auf kleinen Bildschirmen oder bei großer Schrift ist der Inhalt scrollbar.
class OnboardingSlide extends StatelessWidget {
  static const double _maxContentWidth = 480.0;
  static const double _maxIllustrationHeight = 380.0;

  /// Anteil der Seitenhöhe, den die Animation höchstens einnimmt.
  static const double _illustrationHeightFactor = 0.56;

  final Widget illustration;
  final String title;
  final String description;

  const OnboardingSlide({
    super.key,
    required this.illustration,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: math.min(
                          constraints.maxHeight * _illustrationHeightFactor,
                          _maxIllustrationHeight,
                        ),
                        child: illustration,
                      ),
                      const SizedBox(height: 24.0),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 28.0,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12.0),
                      Text(
                        description,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16.0,
                          height: 1.5,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
