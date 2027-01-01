/// Einheit, in der die App Strecken anzeigt.
///
/// Gespeichert und berechnet wird unabhängig davon immer in Metern.
enum DistanceUnit {
  kilometers(
    metersPerUnit: 1000.0,
    nameKey: 'distance_unit_kilometers',
    symbolKey: 'distance_unit_kilometers_symbol',
    speedKey: 'distance_unit_kilometers_speed',
  ),
  miles(
    metersPerUnit: 1609.344,
    nameKey: 'distance_unit_miles',
    symbolKey: 'distance_unit_miles_symbol',
    speedKey: 'distance_unit_miles_speed',
  );

  final double metersPerUnit;

  /// Übersetzungsschlüssel, z. B. für „Kilometer“.
  final String nameKey;

  /// Übersetzungsschlüssel, z. B. für „km“.
  final String symbolKey;

  /// Übersetzungsschlüssel der Geschwindigkeit, z. B. für „km/h“.
  final String speedKey;

  const DistanceUnit({
    required this.metersPerUnit,
    required this.nameKey,
    required this.symbolKey,
    required this.speedKey,
  });

  double fromMeters(double meters) => meters / metersPerUnit;

  double toMeters(double distance) => distance * metersPerUnit;
}
