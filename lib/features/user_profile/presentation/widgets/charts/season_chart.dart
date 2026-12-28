import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/axis_ticks.dart';
import '../../../../../core/utils/distance_formatter.dart';
import '../../../../../l10n/app_localizations.dart';

enum SeasonChartStyle { bars, line }

/// Diagramm mit einem Wert je Saison.
///
/// Durch Antippen oder Wischen wählt der Benutzer eine Saison aus. Ihren Wert
/// zeigt die Seite als Text an, daher wird das Diagramm für Screenreader
/// ausgeblendet.
class SeasonChart extends StatelessWidget {
  static const double _height = 180.0;
  static const double _axisWidth = 40.0;

  /// Größer würden sich die Beschriftungen überdecken.
  static const double _maxTextScaleFactor = 1.3;

  final SeasonChartStyle style;
  final List<double> values;
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const SeasonChart({
    super.key,
    required this.style,
    required this.values,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  void _selectAt(double x, double width) {
    final slotWidth = (width - _axisWidth) / values.length;
    final index = ((x - _axisWidth) / slotWidth).floor();
    onSelected(index.clamp(0, values.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context).locale;
    final ticks = calculateAxisTicks(values.reduce(math.max));

    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) => _selectAt(details.localPosition.dx, width),
            onHorizontalDragUpdate: (details) =>
                _selectAt(details.localPosition.dx, width),
            child: CustomPaint(
              size: Size(width, _height),
              painter: _SeasonChartPainter(
                style: style,
                values: values,
                labels: labels,
                selectedIndex: selectedIndex,
                ticks: ticks,
                tickLabels: [
                  for (final tick in ticks)
                    formatDistance(
                      tick,
                      locale,
                      decimalDigits: ticks[1] < 1.0 ? 1 : 0,
                    ),
                ],
                axisWidth: _axisWidth,
                textStyle: DefaultTextStyle.of(
                  context,
                ).style.copyWith(fontSize: 11.0, color: AppColors.mutedText),
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: _maxTextScaleFactor),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SeasonChartPainter extends CustomPainter {
  /// Deckend, damit die Hilfslinien nicht durch die Balken scheinen.
  static final Color _mutedBarColor = Color.alphaBlend(
    AppColors.accent.withValues(alpha: 0.4),
    AppColors.surface,
  );

  static const double _labelAreaHeight = 24.0;
  static const double _topPadding = 10.0;
  static const double _maxBarWidth = 24.0;
  static const double _barWidthFactor = 0.62;
  static const double _barRadius = 4.0;
  static const double _labelSpacing = 6.0;
  static const double _markerRadius = 5.0;
  static const double _markerRingWidth = 2.0;

  final SeasonChartStyle style;
  final List<double> values;
  final List<String> labels;
  final int selectedIndex;
  final List<double> ticks;
  final List<String> tickLabels;
  final double axisWidth;
  final TextStyle textStyle;
  final TextScaler textScaler;

  const _SeasonChartPainter({
    required this.style,
    required this.values,
    required this.labels,
    required this.selectedIndex,
    required this.ticks,
    required this.tickLabels,
    required this.axisWidth,
    required this.textStyle,
    required this.textScaler,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTRB(
      axisWidth,
      _topPadding,
      size.width,
      size.height - _labelAreaHeight,
    );
    _paintGrid(canvas, plot);
    switch (style) {
      case SeasonChartStyle.bars:
        _paintBars(canvas, plot);
      case SeasonChartStyle.line:
        _paintLine(canvas, plot);
    }
    _paintLabels(canvas, plot);
  }

  double _slotWidth(Rect plot) => plot.width / values.length;

  double _xAt(Rect plot, int index) =>
      plot.left + (index + 0.5) * _slotWidth(plot);

  double _yAt(Rect plot, double value) =>
      plot.bottom - plot.height * value / ticks.last;

  void _paintGrid(Canvas canvas, Rect plot) {
    final paint = Paint()..strokeWidth = 1.0;
    for (var index = 0; index < ticks.length; index++) {
      final y = _yAt(plot, ticks[index]);
      // Die Grundlinie ist etwas kräftiger als die Hilfslinien.
      paint.color = AppColors.outline.withValues(alpha: index == 0 ? 1.0 : 0.5);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), paint);

      final label = _layoutText(tickLabels[index]);
      label.paint(
        canvas,
        Offset(
          plot.left - _labelSpacing - label.width,
          y - label.height / 2.0,
        ),
      );
      label.dispose();
    }
  }

  void _paintBars(Canvas canvas, Rect plot) {
    final barWidth = math.min(_maxBarWidth, _slotWidth(plot) * _barWidthFactor);
    for (var index = 0; index < values.length; index++) {
      if (values[index] <= 0.0) {
        continue;
      }
      final x = _xAt(plot, index);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(
            x - barWidth / 2.0,
            // Auch ein sehr kurzer Balken bleibt sichtbar.
            math.min(_yAt(plot, values[index]), plot.bottom - 2.0),
            x + barWidth / 2.0,
            plot.bottom,
          ),
          topLeft: const Radius.circular(_barRadius),
          topRight: const Radius.circular(_barRadius),
        ),
        Paint()
          ..color = index == selectedIndex ? AppColors.accent : _mutedBarColor,
      );
    }
  }

  void _paintLine(Canvas canvas, Rect plot) {
    final points = [
      for (var index = 0; index < values.length; index++)
        Offset(_xAt(plot, index), _yAt(plot, values[index])),
    ];
    final line = Path()..addPolygon(points, false);
    final area = Path()
      ..addPolygon([
        Offset(points.first.dx, plot.bottom),
        ...points,
        Offset(points.last.dx, plot.bottom),
      ], true);
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.accent.withValues(alpha: 0.25),
            AppColors.accent.withValues(alpha: 0.0),
          ],
        ).createShader(plot),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = AppColors.accent,
    );

    final selected = points[selectedIndex];
    canvas.drawLine(
      Offset(selected.dx, plot.top),
      Offset(selected.dx, plot.bottom),
      Paint()
        ..strokeWidth = 1.0
        ..color = AppColors.mutedText.withValues(alpha: 0.5),
    );
    canvas.drawCircle(
      selected,
      _markerRadius + _markerRingWidth,
      Paint()..color = AppColors.surface,
    );
    canvas.drawCircle(
      selected,
      _markerRadius,
      Paint()..color = AppColors.accent,
    );
  }

  /// Zeigt nur so viele Monate, wie nebeneinander passen. Der neueste Monat
  /// ist immer dabei.
  void _paintLabels(Canvas canvas, Rect plot) {
    final painters = [for (final label in labels) _layoutText(label)];
    final widestLabel = painters.map((label) => label.width).reduce(math.max);
    final stride = math.max(
      1,
      ((widestLabel + _labelSpacing) / _slotWidth(plot)).ceil(),
    );
    for (var index = 0; index < painters.length; index++) {
      final label = painters[index];
      if ((painters.length - 1 - index) % stride == 0) {
        final left = (_xAt(plot, index) - label.width / 2.0)
            .clamp(0.0, plot.right - label.width);
        label.paint(canvas, Offset(left, plot.bottom + _labelSpacing));
      }
      label.dispose();
    }
  }

  TextPainter _layoutText(String text) {
    return TextPainter(
      text: TextSpan(text: text, style: textStyle),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();
  }

  @override
  bool shouldRepaint(_SeasonChartPainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.selectedIndex != selectedIndex ||
      !listEquals(oldDelegate.values, values) ||
      !listEquals(oldDelegate.labels, labels) ||
      oldDelegate.textScaler != textScaler;
}
