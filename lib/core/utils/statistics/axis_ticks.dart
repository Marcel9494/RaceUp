import 'dart:math' as math;

const int _intervalCount = 3;
const double _minStep = 0.1;

/// Berechnet gut lesbare Werte für die Achse eines Diagramms, beginnend bei 0.
///
/// Der letzte Wert ist mindestens so groß wie [maximum].
List<double> calculateAxisTicks(double maximum) {
  final step = _niceStep(maximum / _intervalCount);
  final tickCount = math.max(1, (maximum / step - 1e-9).ceil());
  return [for (var index = 0; index <= tickCount; index++) index * step];
}

/// Rundet auf 1, 2 oder 5 mal einer Zehnerpotenz auf.
double _niceStep(double rawStep) {
  if (rawStep <= _minStep) {
    return _minStep;
  }
  final magnitude = math
      .pow(10.0, (math.log(rawStep) / math.ln10).floor())
      .toDouble();
  for (final factor in const [1.0, 2.0, 5.0]) {
    if (rawStep <= factor * magnitude * (1.0 + 1e-9)) {
      return factor * magnitude;
    }
  }
  return 10.0 * magnitude;
}
