import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/formatters/distance_formatter.dart';
import '../../../../../l10n/app_localizations.dart';
import 'onboarding_animation_loop.dart';

/// Mitglieder treten einem Club bei und sammeln gemeinsam Kilometer.
class ClubAnimation extends StatelessWidget {
  static const int _memberCount = 6;
  static const int _totalDistance = 1240;

  static const Offset _center = Offset(160.0, 150.0);
  static const double _orbitRadius = 118.0;
  static const double _memberSize = 44.0;
  static const double _crestRadius = 56.0;

  final bool isActive;

  const ClubAnimation({super.key, required this.isActive});

  static Offset _memberPosition(int member) {
    final angle = -math.pi / 2.0 + member * 2.0 * math.pi / _memberCount;
    return _center + Offset.fromDirection(angle, _orbitRadius);
  }

  static double _memberScale(int member, double progress) {
    final begin = 0.04 + member * 0.045;
    return Interval(
      begin,
      begin + 0.08,
      curve: Curves.easeOutBack,
    ).transform(progress);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return OnboardingAnimationLoop(
      isActive: isActive,
      duration: const Duration(milliseconds: 6500),
      builder: (context, progress) {
        final collected = const Interval(
          0.36,
          0.86,
          curve: Curves.easeInOut,
        ).transform(progress);

        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _ClubPainter(progress: progress, collected: collected),
              ),
            ),
            Positioned.fromRect(
              rect: Rect.fromCircle(center: _center, radius: _crestRadius),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.groups_rounded,
                    size: 38.0,
                    color: AppColors.accent,
                  ),
                  Text(
                    t
                        .translate('onboarding_club_distance')
                        .replaceAll(
                          '{distance}',
                          formatDistance(_totalDistance * collected, t.locale),
                        ),
                    style: const TextStyle(
                      fontSize: 17.0,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [ui.FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            for (var member = 0; member < _memberCount; member++)
              Positioned.fromRect(
                rect: Rect.fromCenter(
                  center: _memberPosition(member),
                  width: _memberSize,
                  height: _memberSize,
                ),
                child: Transform.scale(
                  scale: _memberScale(member, progress),
                  // Das erste Mitglied steht für den Benutzer selbst.
                  child: _Member(isUser: member == 0),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Member extends StatelessWidget {
  final bool isUser;

  const _Member({required this.isUser});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isUser ? AppColors.accent : AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: isUser ? AppColors.accent : AppColors.outline,
          width: 2.0,
        ),
      ),
      child: Icon(
        Icons.directions_run_rounded,
        size: 24.0,
        color: isUser ? AppColors.onAccent : AppColors.mutedText,
      ),
    );
  }
}

class _ClubPainter extends CustomPainter {
  /// Wie oft jedes Mitglied Kilometer an den Club schickt.
  static const int _pulsesPerMember = 3;

  final double progress;
  final double collected;

  const _ClubPainter({required this.progress, required this.collected});

  @override
  void paint(Canvas canvas, Size size) {
    const center = ClubAnimation._center;
    const crestRadius = ClubAnimation._crestRadius;

    for (var member = 0; member < ClubAnimation._memberCount; member++) {
      final memberPosition = ClubAnimation._memberPosition(member);
      final direction = (center - memberPosition).direction;
      final start =
          memberPosition +
          Offset.fromDirection(direction, ClubAnimation._memberSize / 2.0);
      final end = center - Offset.fromDirection(direction, crestRadius + 6.0);
      _paintConnection(canvas, member, start, end);
    }

    canvas.drawCircle(center, crestRadius, Paint()..color = AppColors.surface);

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..color = AppColors.outline;
    canvas.drawCircle(center, crestRadius, ringPaint);
    if (collected > 0.0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: crestRadius),
        -math.pi / 2.0,
        2.0 * math.pi * collected,
        false,
        ringPaint..color = AppColors.accent,
      );
    }
  }

  /// Zeichnet die Verbindung zum Club und die Kilometer, die darauf wandern.
  void _paintConnection(Canvas canvas, int member, Offset start, Offset end) {
    final visibility = ClubAnimation._memberScale(
      member,
      progress,
    ).clamp(0.0, 1.0);
    if (visibility == 0.0) {
      return;
    }
    canvas.drawLine(
      start,
      Offset.lerp(start, end, visibility)!,
      Paint()
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..color = AppColors.outline,
    );

    final begin = 0.32 + member * 0.02;
    final pulses =
        Interval(begin, begin + 0.42).transform(progress) * _pulsesPerMember;
    final pulseProgress = pulses % 1.0;
    if (pulses == 0.0 || pulses >= _pulsesPerMember) {
      return;
    }
    canvas.drawCircle(
      Offset.lerp(start, end, Curves.easeIn.transform(pulseProgress))!,
      4.5,
      Paint()
        ..color = (member == 0 ? AppColors.accent : AppColors.text).withValues(
          alpha: math.sin(math.pi * pulseProgress).clamp(0.0, 1.0),
        ),
    );
  }

  @override
  bool shouldRepaint(_ClubPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.collected != collected;
}
