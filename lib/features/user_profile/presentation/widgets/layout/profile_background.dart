import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';

/// Ganz leichter Farbverlauf in der Signalfarbe, der an der Leiste mit den Tabs
/// ausläuft.
///
/// Folgt der Leiste beim Scrollen. Muss als Kind eines [Stack] verwendet werden.
class ProfileBackground extends StatelessWidget {
  /// Controller der Seite, über dessen Position die Leiste gefunden wird.
  final ScrollController scrollController;

  const ProfileBackground({super.key, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _ProfileBackgroundPainter(
            scrollController: scrollController,
            topPadding: MediaQuery.paddingOf(context).top,
          ),
        ),
      ),
    );
  }
}

class _ProfileBackgroundPainter extends CustomPainter {
  static final List<Color> _colors = [
    AppColors.accent.withValues(alpha: 0.08),
    AppColors.accent.withValues(alpha: 0.05),
    AppColors.accent.withValues(alpha: 0.0),
  ];
  static const List<double> _stops = [0.0, 0.7, 1.0];

  final ScrollController scrollController;

  /// Höhe der Statusleiste und der AppBar über dem Inhalt.
  final double topPadding;

  _ProfileBackgroundPainter({
    required this.scrollController,
    required this.topPadding,
  }) : super(repaint: scrollController);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0.0, 0.0, size.width, _findTabBarTop(size));
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _colors,
          stops: _stops,
        ).createShader(rect),
    );
  }

  /// Die Leiste steht unter dem Kopf, bis er ganz weggescrollt ist.
  double _findTabBarTop(Size size) {
    if (!scrollController.hasClients ||
        !scrollController.position.hasContentDimensions) {
      // Solange das Profil noch lädt, gibt es keine Leiste.
      return size.height;
    }
    final position = scrollController.position;
    final remainingHeader = position.maxScrollExtent - position.pixels;
    return topPadding + (remainingHeader > 0.0 ? remainingHeader : 0.0);
  }

  @override
  bool shouldRepaint(_ProfileBackgroundPainter oldDelegate) =>
      oldDelegate.scrollController != scrollController ||
      oldDelegate.topPadding != topPadding;
}
