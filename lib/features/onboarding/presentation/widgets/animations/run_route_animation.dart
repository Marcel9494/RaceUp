import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/formatters/distance_formatter.dart';
import '../../../../../l10n/app_localizations.dart';
import 'onboarding_animation_loop.dart';

/// Ein Läufer läuft eine Strecke ab, sammelt Kilometer und gewinnt Plätze.
class RunRouteAnimation extends StatelessWidget {
  static const double _totalDistance = 42.2;
  static const int _placesGained = 3;
  static const double _runnerSize = 44.0;

  static final ui.PathMetric _routeMetric = _createRoute()
      .computeMetrics()
      .first;

  final bool isActive;

  const RunRouteAnimation({super.key, required this.isActive});

  static Path _createRoute() {
    return Path()
      ..moveTo(36.0, 262.0)
      ..cubicTo(96.0, 286.0, 150.0, 268.0, 132.0, 222.0)
      ..cubicTo(116.0, 180.0, 60.0, 196.0, 72.0, 152.0)
      ..cubicTo(84.0, 112.0, 166.0, 136.0, 190.0, 172.0)
      ..cubicTo(214.0, 208.0, 276.0, 214.0, 280.0, 164.0)
      ..cubicTo(282.0, 138.0, 262.0, 124.0, 252.0, 104.0);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return OnboardingAnimationLoop(
      isActive: isActive,
      duration: const Duration(milliseconds: 5500),
      builder: (context, progress) {
        final runProgress = const Interval(
          0.04,
          0.72,
          curve: Curves.easeInOut,
        ).transform(progress);
        final chipScale = const Interval(
          0.74,
          0.84,
          curve: Curves.easeOutBack,
        ).transform(progress);
        final runnerPosition = _routeMetric
            .getTangentForOffset(_routeMetric.length * runProgress)!
            .position;

        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _RoutePainter(
                  routeMetric: _routeMetric,
                  progress: runProgress,
                ),
              ),
            ),
            Positioned(
              left: 8.0,
              top: 8.0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.translate('onboarding_run_season_label'),
                    style: const TextStyle(
                      fontSize: 14.0,
                      color: AppColors.mutedText,
                    ),
                  ),
                  Text(
                    t
                        .translate('onboarding_run_distance')
                        .replaceAll(
                          '{distance}',
                          formatDistance(
                            _totalDistance * runProgress,
                            t.locale,
                            decimalDigits: 1,
                          ),
                        ),
                    style: const TextStyle(
                      fontSize: 34.0,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [ui.FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: runnerPosition.dx - _runnerSize / 2.0,
              top: runnerPosition.dy - _runnerSize / 2.0,
              child: const _Runner(size: _runnerSize),
            ),
            Positioned(
              right: 8.0,
              top: 36.0,
              child: Transform.scale(
                scale: chipScale,
                child: _PlacesGainedChip(
                  text: t
                      .translate('onboarding_run_places_gained')
                      .replaceAll('{places}', '$_placesGained'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Runner extends StatelessWidget {
  final double size;

  const _Runner({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.accent,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.background, width: 4.0),
      ),
      child: const Icon(
        Icons.directions_run_rounded,
        size: 24.0,
        color: AppColors.onAccent,
      ),
    );
  }
}

class _PlacesGainedChip extends StatelessWidget {
  final String text;

  const _PlacesGainedChip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8.0, 6.0, 12.0, 6.0),
      decoration: BoxDecoration(
        color: AppColors.promotion,
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.arrow_upward_rounded,
            size: 16.0,
            color: AppColors.background,
          ),
          const SizedBox(width: 4.0),
          Text(
            text,
            style: const TextStyle(
              fontSize: 14.0,
              fontWeight: FontWeight.w700,
              color: AppColors.background,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  static const int _markerCount = 6;

  final ui.PathMetric routeMetric;
  final double progress;

  const _RoutePainter({required this.routeMetric, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    _paintStreets(canvas);

    final routePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 7.0
      ..color = AppColors.outline;
    canvas.drawPath(
      routeMetric.extractPath(0.0, routeMetric.length),
      routePaint,
    );
    canvas.drawPath(
      routeMetric.extractPath(0.0, routeMetric.length * progress),
      routePaint..color = AppColors.accent,
    );

    // Zwischenmarken auf der Strecke, die der Läufer nach und nach erreicht.
    for (var marker = 0; marker <= _markerCount; marker++) {
      final markerProgress = marker / _markerCount;
      final position = routeMetric
          .getTangentForOffset(routeMetric.length * markerProgress)!
          .position;
      canvas.drawCircle(
        position,
        2.5,
        Paint()
          ..color = progress >= markerProgress
              ? AppColors.onAccent
              : AppColors.mutedText,
      );
    }
  }

  void _paintStreets(Canvas canvas) {
    final streetPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.0
      ..color = AppColors.surface;
    const streets = [
      (Offset(8.0, 128.0), Offset(312.0, 88.0)),
      (Offset(8.0, 212.0), Offset(312.0, 172.0)),
      (Offset(8.0, 292.0), Offset(312.0, 252.0)),
      (Offset(28.0, 100.0), Offset(52.0, 296.0)),
      (Offset(112.0, 100.0), Offset(136.0, 296.0)),
      (Offset(196.0, 84.0), Offset(220.0, 296.0)),
      (Offset(276.0, 76.0), Offset(302.0, 296.0)),
    ];
    for (final (start, end) in streets) {
      canvas.drawLine(start, end, streetPaint);
    }
  }

  @override
  bool shouldRepaint(_RoutePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
