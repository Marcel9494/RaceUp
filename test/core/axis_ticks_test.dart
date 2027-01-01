import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/statistics/axis_ticks.dart';

void main() {
  test('wählt runde Werte bis über den höchsten Wert', () {
    expect(calculateAxisTicks(74.0), [0.0, 50.0, 100.0]);
    expect(calculateAxisTicks(60.0), [0.0, 20.0, 40.0, 60.0]);
    expect(calculateAxisTicks(1240.0), [0.0, 500.0, 1000.0, 1500.0]);
  });

  test('funktioniert auch ohne Kilometer', () {
    expect(calculateAxisTicks(0.0), [0.0, 0.1]);
  });
}
