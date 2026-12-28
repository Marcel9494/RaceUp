/// Klassische Wettkampfdistanzen, von der kürzesten zur längsten.
enum RaceDistance {
  fiveKilometers(5000.0),
  tenKilometers(10000.0),
  halfMarathon(21097.5),
  marathon(42195.0);

  final double distanceInMeters;

  const RaceDistance(this.distanceInMeters);
}
