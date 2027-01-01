import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/activity/split_calculator.dart';
import 'package:race_up/data/helper_models/activity_split.dart';
import 'package:race_up/data/helper_models/settings/distance_unit.dart';

void main() {
  group('findKilometerTimes', () {
    test('schätzt die Zeit zwischen zwei Messungen', () {
      expect(
        findKilometerTimes(
          (distanceInMeters: 990.0, elapsed: const Duration(seconds: 300)),
          (distanceInMeters: 1010.0, elapsed: const Duration(seconds: 306)),
        ),
        [const Duration(seconds: 303)],
      );
    });

    test('erkennt mehrere Kilometer nach einer Lücke im GPS', () {
      expect(
        findKilometerTimes(
          (distanceInMeters: 500.0, elapsed: const Duration(minutes: 2)),
          (distanceInMeters: 2500.0, elapsed: const Duration(minutes: 12)),
        ),
        const [
          Duration(minutes: 4, seconds: 30),
          Duration(minutes: 9, seconds: 30),
        ],
      );
    });

    test('zählt einen genau erreichten Kilometer nur einmal', () {
      const start = (distanceInMeters: 980.0, elapsed: Duration(seconds: 294));
      const kilometer = (
        distanceInMeters: 1000.0,
        elapsed: Duration(seconds: 300),
      );
      const end = (distanceInMeters: 1020.0, elapsed: Duration(seconds: 306));
      expect(findKilometerTimes(start, kilometer), [
        const Duration(seconds: 300),
      ]);
      expect(findKilometerTimes(kilometer, end), isEmpty);
    });

    test('findet im Stehen keinen Kilometer', () {
      expect(
        findKilometerTimes(
          (distanceInMeters: 1200.0, elapsed: const Duration(minutes: 6)),
          (distanceInMeters: 1200.0, elapsed: const Duration(minutes: 7)),
        ),
        isEmpty,
      );
    });
  });

  group('calculateSplits', () {
    test('berechnet jeden Kilometer und die restliche Strecke', () {
      final splits = calculateSplits(
        kilometerTimes: const [Duration(seconds: 320), Duration(seconds: 620)],
        duration: const Duration(seconds: 780),
        distanceInMeters: 2500.0,
      );
      expect(splits, const [
        ActivitySplit(
          endDistanceInMeters: 1000.0,
          elapsed: Duration(seconds: 320),
          pace: Duration(seconds: 320),
        ),
        ActivitySplit(
          endDistanceInMeters: 2000.0,
          elapsed: Duration(seconds: 620),
          pace: Duration(seconds: 300),
        ),
        ActivitySplit(
          endDistanceInMeters: 2500.0,
          elapsed: Duration(seconds: 780),
          pace: Duration(seconds: 320),
          isFullUnit: false,
        ),
      ]);
      expect(findFastestSplit(splits), splits[1]);
    });

    test('lässt eine sehr kurze Reststrecke weg', () {
      final splits = calculateSplits(
        kilometerTimes: const [Duration(seconds: 320)],
        duration: const Duration(seconds: 340),
        distanceInMeters: 1040.0,
      );
      expect(splits, hasLength(1));
      expect(findFastestSplit(splits), isNull);
    });

    test('schätzt die Zeiten der Meilen aus denen der Kilometer', () {
      final splits = calculateSplits(
        // Die ersten beiden Kilometer sind langsamer als die letzten drei.
        kilometerTimes: const [
          Duration(seconds: 360),
          Duration(seconds: 720),
          Duration(seconds: 1020),
          Duration(seconds: 1320),
          Duration(seconds: 1620),
        ],
        duration: const Duration(seconds: 1620),
        distanceInMeters: 5000.0,
        unit: DistanceUnit.miles,
      );
      expect(splits, hasLength(4));
      expect(splits[0].endDistanceInMeters, closeTo(1609.3, 0.1));
      // 1,609 km mit 6:00 pro Kilometer.
      expect(splits[0].elapsed, const Duration(seconds: 579));
      // 2 km mit 6:00 und 1,219 km mit 5:00 pro Kilometer.
      expect(splits[1].elapsed, const Duration(seconds: 1086));
      expect(splits[2].elapsed, const Duration(seconds: 1568));
      expect(splits[3].isFullUnit, isFalse);
      expect(splits[3].elapsed, const Duration(seconds: 1620));
      expect(findFastestSplit(splits), splits[2]);
    });

    test('ist ohne eine ganze Meile leer', () {
      expect(
        calculateSplits(
          kilometerTimes: const [Duration(seconds: 320)],
          duration: const Duration(seconds: 480),
          distanceInMeters: 1500.0,
          unit: DistanceUnit.miles,
        ),
        isEmpty,
      );
    });

    test('ist ohne Zwischenzeiten leer', () {
      expect(
        calculateSplits(
          kilometerTimes: const [],
          duration: const Duration(minutes: 20),
          distanceInMeters: 4000.0,
        ),
        isEmpty,
      );
    });
  });
}
