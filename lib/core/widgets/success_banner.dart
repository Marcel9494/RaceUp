import 'package:flutter/material.dart';

import '../styles/app_colors.dart';

/// Gut sichtbare Erfolgsmeldung am oberen Bildschirmrand.
///
/// Gleitet herein, bleibt kurz stehen und verschwindet von selbst. Lässt sich
/// auch nach oben wegwischen.
class SuccessBanner extends StatefulWidget {
  final String message;

  /// Wird aufgerufen, sobald die Meldung nicht mehr zu sehen ist.
  final VoidCallback onDismissed;

  const SuccessBanner({
    super.key,
    required this.message,
    required this.onDismissed,
  });

  @override
  State<SuccessBanner> createState() => _SuccessBannerState();
}

class _SuccessBannerState extends State<SuccessBanner>
    with SingleTickerProviderStateMixin {
  static const Duration _duration = Duration(milliseconds: 4000);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
    // Die Meldung bleibt auch ohne Animationen lange genug zu sehen.
    animationBehavior: AnimationBehavior.preserve,
  );
  late final Animation<Offset> _position = TweenSequence<Offset>([
    TweenSequenceItem(
      tween: Tween(
        begin: const Offset(0.0, -1.5),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 8.0,
    ),
    TweenSequenceItem(tween: ConstantTween(Offset.zero), weight: 85.0),
    TweenSequenceItem(
      tween: Tween(
        begin: Offset.zero,
        end: const Offset(0.0, -1.5),
      ).chain(CurveTween(curve: Curves.easeInCubic)),
      weight: 7.0,
    ),
  ]).animate(_controller);

  @override
  void initState() {
    super.initState();
    _controller
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onDismissed();
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: SlideTransition(
          position: _position,
          child: Dismissible(
            key: const ValueKey('success_banner'),
            direction: DismissDirection.up,
            resizeDuration: null,
            onDismissed: (direction) => widget.onDismissed(),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Semantics(
                liveRegion: true,
                container: true,
                child: _buildCard(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard() {
    return Material(
      // Deckend, damit der Inhalt darunter nicht durchscheint.
      color: Color.alphaBlend(
        AppColors.success.withValues(alpha: 0.12),
        AppColors.surface,
      ),
      elevation: 8.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
        side: const BorderSide(color: AppColors.success, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              size: 30.0,
              color: AppColors.success,
            ),
            const SizedBox(width: 14.0),
            Expanded(
              child: Text(
                widget.message,
                style: const TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                  color: AppColors.success,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
