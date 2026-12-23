import 'package:flutter/material.dart';

/// Spielt eine Onboarding-Animation in Dauerschleife ab, solange ihre Seite
/// sichtbar ist.
///
/// Der [builder] zeichnet auf einer festen Fläche von [canvasSize], die an den
/// verfügbaren Platz angepasst wird. Sind Animationen in den
/// Bedienungshilfen des Geräts deaktiviert, wird ein Standbild gezeigt.
class OnboardingAnimationLoop extends StatefulWidget {
  static const Size canvasSize = Size(320.0, 300.0);

  /// Fortschritt des Standbilds. Hier sind alle Elemente vollständig zu sehen.
  static const double _stillProgress = 0.92;
  static const double _fadeInEnd = 0.05;
  static const double _fadeOutStart = 0.95;

  final bool isActive;
  final Duration duration;

  /// Zeichnet die Animation zum Fortschritt `progress` (0 bis 1).
  final Widget Function(BuildContext context, double progress) builder;

  const OnboardingAnimationLoop({
    super.key,
    required this.isActive,
    required this.duration,
    required this.builder,
  });

  @override
  State<OnboardingAnimationLoop> createState() =>
      _OnboardingAnimationLoopState();
}

class _OnboardingAnimationLoopState extends State<OnboardingAnimationLoop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// Ab dem zweiten Durchlauf wird die Animation weich eingeblendet.
  bool _isRepetition = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener(_onStatusChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updatePlayback();
  }

  @override
  void didUpdateWidget(OnboardingAnimationLoop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      _updatePlayback();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed && widget.isActive) {
      _isRepetition = true;
      _controller.forward(from: 0.0);
    }
  }

  void _updatePlayback() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = OnboardingAnimationLoop._stillProgress;
    } else if (!widget.isActive) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _isRepetition = false;
      _controller.forward(from: 0.0);
    }
  }

  double _opacity(double progress) {
    if (progress > OnboardingAnimationLoop._fadeOutStart) {
      return (1.0 - progress) / (1.0 - OnboardingAnimationLoop._fadeOutStart);
    }
    if (_isRepetition && progress < OnboardingAnimationLoop._fadeInEnd) {
      return progress / OnboardingAnimationLoop._fadeInEnd;
    }
    return 1.0;
  }

  @override
  Widget build(BuildContext context) {
    // Der Text unter der Animation erklärt den Inhalt, daher wird sie für
    // Screenreader ausgeblendet.
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: FittedBox(
          child: MediaQuery.withNoTextScaling(
            child: SizedBox.fromSize(
              size: OnboardingAnimationLoop.canvasSize,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => Opacity(
                  opacity: _opacity(_controller.value),
                  child: widget.builder(context, _controller.value),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
