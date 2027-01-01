import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/statistics/activity_level.dart';

void main() {
  test('stuft einen Tag nach der Strecke ein', () {
    expect(calculateActivityLevel(0.0), 0);
    expect(calculateActivityLevel(1200.0), 1);
    expect(calculateActivityLevel(5000.0), 2);
    expect(calculateActivityLevel(10000.0), 3);
    expect(calculateActivityLevel(21100.0), maxActivityLevel);
    expect(calculateActivityLevel(42200.0), maxActivityLevel);
  });
}
