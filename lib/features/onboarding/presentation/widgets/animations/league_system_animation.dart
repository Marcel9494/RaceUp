import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/league/league_scope_name.dart';
import '../../../../../core/utils/user/locale_code.dart';
import '../../../../../data/helper_models/league/league_scope.dart';
import '../../../../../l10n/app_localizations.dart';
import 'onboarding_animation_loop.dart';

/// Die Ligen als Pyramide: eine 1. Liga, zwei 2. Ligen, vier 3. Ligen usw.
///
/// Der Benutzer steigt darin Ebene für Ebene bis in die 1. Liga auf.
class LeagueSystemAnimation extends StatelessWidget {
  static const int _levelCount = 4;

  /// Liga des Benutzers auf jeder Ebene, von oben nach unten.
  static const List<int> _userLeagues = [0, 1, 2, 5];

  /// Breite einer Liga auf jeder Ebene, von oben nach unten.
  static const List<double> _leagueWidths = [84.0, 68.0, 46.0, 26.0];

  static const double _leagueHeight = 36.0;
  static const double _levelSpacing = 62.0;
  static const double _firstLevelCenter = 74.0;
  static const double _pyramidLeft = 64.0;
  static const double _pyramidWidth = 256.0;
  static const double _userSize = 32.0;
  static const double _trophySize = 30.0;

  final bool isActive;

  const LeagueSystemAnimation({super.key, required this.isActive});

  /// Auf jeder Ebene gibt es doppelt so viele Ligen wie auf der darüber.
  static int _leagueCount(int level) => 1 << level;

  static Offset _leagueCenter(int level, int league) {
    final slotWidth = _pyramidWidth / _leagueCount(level);
    return Offset(
      _pyramidLeft + (league + 0.5) * slotWidth,
      _firstLevelCenter + level * _levelSpacing,
    );
  }

  static Rect _leagueRect(int level, int league) {
    return Rect.fromCenter(
      center: _leagueCenter(level, league),
      width: _leagueWidths[level],
      height: _leagueHeight,
    );
  }

  /// Die Ebenen erscheinen nacheinander von oben nach unten.
  static double _levelVisibility(int level, double progress) {
    final begin = 0.03 + level * 0.06;
    return Interval(
      begin,
      begin + 0.08,
      curve: Curves.easeOut,
    ).transform(progress);
  }

  /// Anzahl der Aufstiege. Zwischenwerte liegen auf dem Weg zur nächsten Liga.
  static double _promotionsAt(double progress) {
    const curve = Curves.easeInOut;
    return const Interval(0.36, 0.46, curve: curve).transform(progress) +
        const Interval(0.51, 0.61, curve: curve).transform(progress) +
        const Interval(0.66, 0.76, curve: curve).transform(progress);
  }

  static Offset _userPosition(double promotions) {
    const lowestLevel = _levelCount - 1;
    final completed = promotions.floor().clamp(0, lowestLevel - 1);
    final level = lowestLevel - completed;
    return Offset.lerp(
      _leagueCenter(level, _userLeagues[level]),
      _leagueCenter(level - 1, _userLeagues[level - 1]),
      promotions - completed,
    )!;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final countryCode = deviceCountryCode();

    return OnboardingAnimationLoop(
      isActive: isActive,
      duration: const Duration(milliseconds: 7000),
      builder: (context, progress) {
        final promotions = _promotionsAt(progress);
        final currentLevel = _levelCount - 1 - promotions.round();
        final userPosition = _userPosition(promotions);
        final userScale = const Interval(
          0.28,
          0.35,
          curve: Curves.easeOutBack,
        ).transform(progress);
        final trophyScale = const Interval(
          0.77,
          0.87,
          curve: Curves.easeOutBack,
        ).transform(progress);

        return Stack(
          children: [
            Positioned(
              left: 0.0,
              right: 0.0,
              top: 0.0,
              // Verkleinert die Chips, falls eine Schrift breiter ausfällt.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    _LeagueTypeChip(
                      icon: Icons.flag_rounded,
                      text: leagueScopeName(
                        t,
                        LeagueScope.national,
                        countryCode: countryCode,
                      ),
                    ),
                    const SizedBox(width: 10.0),
                    _LeagueTypeChip(
                      icon: Icons.public_rounded,
                      text: leagueScopeName(
                        t,
                        LeagueScope.international,
                        countryCode: countryCode,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: _LeaguePyramidPainter(
                  progress: progress,
                  promotions: promotions,
                  isUserVisible: userScale > 0.0,
                ),
              ),
            ),
            for (var level = 0; level < _levelCount; level++)
              Positioned(
                left: 0.0,
                top:
                    _firstLevelCenter +
                    level * _levelSpacing -
                    _leagueHeight / 2.0,
                width: _pyramidLeft - 4.0,
                height: _leagueHeight,
                child: Opacity(
                  opacity: _levelVisibility(level, progress),
                  child: _LevelLabel(
                    text: t
                        .translate('onboarding_league_system_level')
                        .replaceAll('{level}', '${level + 1}'),
                    isCurrent: userScale > 0.0 && level == currentLevel,
                  ),
                ),
              ),
            Positioned(
              left: _leagueRect(0, 0).right + 12.0,
              top: _firstLevelCenter - _trophySize / 2.0,
              child: Transform.scale(
                scale: trophyScale,
                child: const Icon(
                  Icons.emoji_events_rounded,
                  size: _trophySize,
                  color: AppColors.accent,
                ),
              ),
            ),
            Positioned(
              left: userPosition.dx - _userSize / 2.0,
              top: userPosition.dy - _userSize / 2.0,
              child: Transform.scale(scale: userScale, child: const _User()),
            ),
          ],
        );
      },
    );
  }
}

class _LeagueTypeChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _LeagueTypeChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10.0, 5.0, 12.0, 5.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15.0),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16.0, color: AppColors.accent),
          const SizedBox(width: 6.0),
          Text(text, style: const TextStyle(fontSize: 13.0, height: 1.2)),
        ],
      ),
    );
  }
}

class _LevelLabel extends StatelessWidget {
  final String text;
  final bool isCurrent;

  const _LevelLabel({required this.text, required this.isCurrent});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        style: TextStyle(
          fontSize: 13.0,
          fontWeight: FontWeight.w700,
          color: isCurrent ? AppColors.accent : AppColors.mutedText,
        ),
      ),
    );
  }
}

class _User extends StatelessWidget {
  const _User();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: LeagueSystemAnimation._userSize,
      height: LeagueSystemAnimation._userSize,
      decoration: BoxDecoration(
        color: AppColors.accent,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.background, width: 3.0),
      ),
      child: const Icon(
        Icons.directions_run_rounded,
        size: 18.0,
        color: AppColors.onAccent,
      ),
    );
  }
}

class _LeaguePyramidPainter extends CustomPainter {
  static const int _levelCount = LeagueSystemAnimation._levelCount;
  static const List<int> _userLeagues = LeagueSystemAnimation._userLeagues;

  final double progress;
  final double promotions;
  final bool isUserVisible;

  const _LeaguePyramidPainter({
    required this.progress,
    required this.promotions,
    required this.isUserVisible,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Von unten nach oben, damit die Ligen über den Verbindungen liegen.
    for (var level = _levelCount - 1; level > 0; level--) {
      _paintConnections(canvas, level);
    }
    _paintUserPath(canvas);
    for (var level = 0; level < _levelCount; level++) {
      _paintLeagues(canvas, level);
    }
  }

  void _paintConnections(Canvas canvas, int level) {
    final connectionPaint = Paint()
      ..strokeWidth = 2.0
      ..color = AppColors.outline.withValues(
        alpha: LeagueSystemAnimation._levelVisibility(level, progress),
      );
    final leagueCount = LeagueSystemAnimation._leagueCount(level);
    for (var league = 0; league < leagueCount; league++) {
      canvas.drawLine(
        LeagueSystemAnimation._leagueCenter(level - 1, league ~/ 2),
        LeagueSystemAnimation._leagueCenter(level, league),
        connectionPaint,
      );
    }
  }

  /// Der bisherige Weg des Benutzers in der Signalfarbe.
  void _paintUserPath(Canvas canvas) {
    if (promotions == 0.0) {
      return;
    }
    const lowestLevel = _levelCount - 1;
    final path = Path();
    final start = LeagueSystemAnimation._leagueCenter(
      lowestLevel,
      _userLeagues[lowestLevel],
    );
    path.moveTo(start.dx, start.dy);
    for (var step = 1; step <= promotions.floor(); step++) {
      final level = lowestLevel - step;
      final league = LeagueSystemAnimation._leagueCenter(
        level,
        _userLeagues[level],
      );
      path.lineTo(league.dx, league.dy);
    }
    final userPosition = LeagueSystemAnimation._userPosition(promotions);
    path.lineTo(userPosition.dx, userPosition.dy);

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeJoin = StrokeJoin.round
        ..color = AppColors.accent,
    );
  }

  void _paintLeagues(Canvas canvas, int level) {
    final visibility = LeagueSystemAnimation._levelVisibility(level, progress);
    if (visibility == 0.0) {
      return;
    }
    final isReached =
        isUserVisible && promotions >= _levelCount - 1 - level - 0.5;
    final leagueCount = LeagueSystemAnimation._leagueCount(level);
    for (var league = 0; league < leagueCount; league++) {
      final isUserLeague = isReached && league == _userLeagues[level];
      final shape = RRect.fromRectAndRadius(
        LeagueSystemAnimation._leagueRect(level, league),
        const Radius.circular(8.0),
      );
      canvas.drawRRect(
        shape,
        Paint()..color = AppColors.surface.withValues(alpha: visibility),
      );
      canvas.drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = isUserLeague ? 2.0 : 1.5
          ..color = (isUserLeague ? AppColors.accent : AppColors.outline)
              .withValues(alpha: visibility),
      );
    }
  }

  @override
  bool shouldRepaint(_LeaguePyramidPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
