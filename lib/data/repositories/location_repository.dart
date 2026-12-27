import 'package:geolocator/geolocator.dart';

import '../helper_models/geo_position.dart';
import '../helper_models/location_request_exception.dart';

/// Einzige Stelle mit Zugriff auf den Standort des Geräts.
///
/// Wirft bei Fehlern eine [LocationRequestException].
class LocationRepository {
  static const Duration _timeLimit = Duration(seconds: 30);

  /// Fragt den Benutzer nach dem Zugriff, falls er ihn noch nicht erlaubt hat.
  Future<void> requestAccess() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    switch (permission) {
      case LocationPermission.whileInUse || LocationPermission.always:
        return;
      case LocationPermission.deniedForever:
        throw const LocationRequestException(
          LocationErrorType.accessDeniedForever,
        );
      case LocationPermission.denied || LocationPermission.unableToDetermine:
        throw const LocationRequestException(LocationErrorType.accessDenied);
    }
  }

  /// Sind die Standortdienste ausgeschaltet, bietet Android an, sie
  /// einzuschalten.
  Future<GeoPosition> loadCurrentPosition() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: _timeLimit),
      );
      return GeoPosition(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on LocationServiceDisabledException {
      throw const LocationRequestException(LocationErrorType.serviceDisabled);
    }
  }
}
