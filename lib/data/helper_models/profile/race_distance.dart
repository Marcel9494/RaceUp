import '../../../core/consts/distance_consts.dart';

/// Klassische Wettkampfdistanzen, von der kürzesten zur längsten.
enum RaceDistance {
  fiveKilometers(5000.0, 'race_distance_5k'),
  tenKilometers(10000.0, 'race_distance_10k'),
  halfMarathon(halfMarathonInMeters, 'race_distance_half_marathon'),
  marathon(marathonInMeters, 'race_distance_marathon');

  final double distanceInMeters;

  /// Übersetzungsschlüssel der Bezeichnung.
  final String titleKey;

  const RaceDistance(this.distanceInMeters, this.titleKey);

  /// Längste Wettkampfdistanz, die ein Lauf erreicht, oder `null`, wenn er
  /// kürzer als alle ist.
  static RaceDistance? longestWithin(double distanceInMeters) {
    for (final race in values.reversed) {
      if (distanceInMeters >= race.distanceInMeters) {
        return race;
      }
    }
    return null;
  }
}
