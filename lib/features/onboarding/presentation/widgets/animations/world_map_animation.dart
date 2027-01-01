import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/formatters/distance_formatter.dart';
import '../../../../../l10n/app_localizations.dart';
import 'onboarding_animation_loop.dart';
import 'world_land_points.dart';

/// Eine Weltkugel dreht sich nach Europa, während Läufe und Clubs erscheinen.
class WorldMapAnimation extends StatelessWidget {
  static const double _runDistance = 8.2;

  final bool isActive;

  const WorldMapAnimation({super.key, required this.isActive});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return OnboardingAnimationLoop(
      isActive: isActive,
      duration: const Duration(milliseconds: 7000),
      builder: (context, progress) {
        final cardProgress = const Interval(
          0.64,
          0.74,
          curve: Curves.easeOutCubic,
        ).transform(progress);

        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _GlobePainter(progress: progress)),
            ),
            Positioned(
              left: 0.0,
              right: 0.0,
              top: 0.0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LegendEntry(
                    color: AppColors.accent,
                    text: t.translate('onboarding_map_runs'),
                  ),
                  const SizedBox(width: 20.0),
                  _LegendEntry(
                    color: AppColors.text,
                    text: t.translate('onboarding_map_clubs'),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 56.0,
              right: 56.0,
              top: 236.0 + 24.0 * (1.0 - cardProgress),
              height: 60.0,
              child: Opacity(
                opacity: cardProgress,
                child: _RunCard(
                  name: t.translate('onboarding_map_run_name'),
                  distance: t
                      .translate('onboarding_run_distance')
                      .replaceAll(
                        '{distance}',
                        formatDistance(
                          _runDistance,
                          t.locale,
                          decimalDigits: 1,
                        ),
                      ),
                  routeProgress: const Interval(
                    0.7,
                    0.88,
                    curve: Curves.easeInOut,
                  ).transform(progress),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LegendEntry extends StatelessWidget {
  final Color color;
  final String text;

  const _LegendEntry({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10.0,
          height: 10.0,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6.0),
        Text(
          text,
          style: const TextStyle(fontSize: 14.0, color: AppColors.mutedText),
        ),
      ],
    );
  }
}

class _RunCard extends StatelessWidget {
  final String name;
  final String distance;
  final double routeProgress;

  const _RunCard({
    required this.name,
    required this.distance,
    required this.routeProgress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.outline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 16.0,
            offset: Offset(0.0, 4.0),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48.0,
            height: 36.0,
            child: CustomPaint(
              painter: _MiniRoutePainter(progress: routeProgress),
            ),
          ),
          const SizedBox(width: 14.0),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  distance,
                  style: const TextStyle(
                    fontSize: 14.0,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniRoutePainter extends CustomPainter {
  final double progress;

  const _MiniRoutePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0.0) {
      return;
    }
    final route = Path()
      ..moveTo(4.0, 30.0)
      ..cubicTo(10.0, 8.0, 20.0, 6.0, 22.0, 18.0)
      ..cubicTo(24.0, 32.0, 36.0, 32.0, 44.0, 6.0);
    final routeMetric = route.computeMetrics().first;
    canvas.drawPath(
      routeMetric.extractPath(0.0, routeMetric.length * progress),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 4.0
        ..color = AppColors.accent,
    );
  }

  @override
  bool shouldRepaint(_MiniRoutePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

typedef _Pin = ({
  double latitude,
  double longitude,
  bool isClub,
  double appearsAt,
});

class _GlobePainter extends CustomPainter {
  static const Offset _center = Offset(160.0, 146.0);
  static const double _radius = 114.0;

  /// Blick auf die Erde: Drehung vom Atlantik vor Amerika bis nach Europa.
  static const double _viewLatitude = 28.0;
  static const double _startLongitude = -85.0;
  static const double _endLongitude = 12.0;

  static const List<_Pin> _pins = [
    (latitude: 41.0, longitude: -74.0, isClub: false, appearsAt: 0.06),
    (latitude: -23.0, longitude: -46.0, isClub: true, appearsAt: 0.14),
    (latitude: 64.0, longitude: -21.0, isClub: false, appearsAt: 0.24),
    (latitude: 39.0, longitude: -8.0, isClub: true, appearsAt: 0.32),
    (latitude: 6.0, longitude: 3.0, isClub: false, appearsAt: 0.38),
    (latitude: 30.0, longitude: 31.0, isClub: true, appearsAt: 0.44),
    (latitude: 60.0, longitude: 25.0, isClub: true, appearsAt: 0.5),
    (latitude: 50.0, longitude: 10.0, isClub: false, appearsAt: 0.58),
  ];

  final double progress;

  const _GlobePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final viewLongitude = ui.lerpDouble(
      _startLongitude,
      _endLongitude,
      const Interval(0.0, 0.6, curve: Curves.easeInOut).transform(progress),
    )!;

    final globe = Rect.fromCircle(center: _center, radius: _radius);
    canvas.drawCircle(
      _center,
      _radius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.45),
          radius: 0.95,
          colors: [Color(0xFF1C4043), AppColors.surface],
        ).createShader(globe),
    );

    final landPaint = Paint();
    for (var index = 0; index < worldLandPoints.length; index += 2) {
      final point = _project(
        worldLandPoints[index].toDouble(),
        worldLandPoints[index + 1].toDouble(),
        viewLongitude,
      );
      if (point.depth <= 0.0) {
        continue;
      }
      landPaint.color = AppColors.mutedText.withValues(
        alpha: 0.2 + 0.6 * point.depth,
      );
      canvas.drawCircle(point.position, 1.4 + 1.0 * point.depth, landPaint);
    }

    for (final pin in _pins) {
      _paintPin(canvas, pin, viewLongitude);
    }
  }

  void _paintPin(Canvas canvas, _Pin pin, double viewLongitude) {
    final point = _project(pin.latitude, pin.longitude, viewLongitude);
    if (progress <= pin.appearsAt || point.depth <= 0.05) {
      return;
    }
    final color = pin.isClub ? AppColors.text : AppColors.accent;
    final ripple = Interval(
      pin.appearsAt,
      pin.appearsAt + 0.14,
      curve: Curves.easeOut,
    ).transform(progress);
    final scale = Interval(
      pin.appearsAt,
      pin.appearsAt + 0.07,
      curve: Curves.easeOutBack,
    ).transform(progress);

    canvas.drawCircle(
      point.position,
      6.0 + 18.0 * ripple,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = color.withValues(alpha: 1.0 - ripple),
    );
    canvas.drawCircle(
      point.position,
      8.0 * scale,
      Paint()..color = AppColors.background,
    );
    canvas.drawCircle(point.position, 5.5 * scale, Paint()..color = color);
  }

  /// Orthografische Projektion auf die Weltkugel.
  ///
  /// `depth` ist 1 in der Mitte, 0 am Rand und negativ auf der Rückseite.
  static ({Offset position, double depth}) _project(
    double latitude,
    double longitude,
    double viewLongitude,
  ) {
    const degree = math.pi / 180.0;
    final lat = latitude * degree;
    final lon = (longitude - viewLongitude) * degree;
    const viewLat = _viewLatitude * degree;

    final x = math.cos(lat) * math.sin(lon);
    final y =
        math.cos(viewLat) * math.sin(lat) -
        math.sin(viewLat) * math.cos(lat) * math.cos(lon);
    final depth =
        math.sin(viewLat) * math.sin(lat) +
        math.cos(viewLat) * math.cos(lat) * math.cos(lon);
    return (position: _center + Offset(x, -y) * _radius, depth: depth);
  }

  @override
  bool shouldRepaint(_GlobePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
