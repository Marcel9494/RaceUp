import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/activity/split_calculator.dart';
import 'package:race_up/data/helper_models/activity_split.dart';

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
          isFullKilometer: false,
        ),
      ]);
      expect(findFastestKilometer(splits), splits[1]);
    });

    test('lässt eine sehr kurze Reststrecke weg', () {
      final splits = calculateSplits(
        kilometerTimes: const [Duration(seconds: 320)],
        duration: const Duration(seconds: 340),
        distanceInMeters: 1040.0,
      );
      expect(splits, hasLength(1));
      expect(findFastestKilometer(splits), isNull);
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
