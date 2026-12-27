/// Gründe, aus denen der Standort nicht angezeigt werden kann.
enum LocationErrorType {
  accessDenied,

  /// Das Gerät fragt nicht mehr nach. Der Zugriff lässt sich nur noch in den
  /// Einstellungen des Geräts erlauben.
  accessDeniedForever,

  /// Die Standortdienste des Geräts sind ausgeschaltet.
  serviceDisabled,
  unknown,
}

/// Fehler, den das LocationRepository wirft.
class LocationRequestException implements Exception {
  final LocationErrorType type;

  const LocationRequestException(this.type);

  @override
  String toString() => 'LocationRequestException($type)';
}
