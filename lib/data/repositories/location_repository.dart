import 'package:geolocator/geolocator.dart';

import '../helper_models/exceptions/location_request_exception.dart';
import '../helper_models/geo_position.dart';
import '../helper_models/recording/track_point.dart';
import '../helper_models/recording/tracking_notification.dart';

/// Einzige Stelle mit Zugriff auf den Standort des Geräts.
///
/// Wirft bei Fehlern eine [LocationRequestException].
class LocationRepository {
  static const Duration _timeLimit = Duration(seconds: 30);

  /// So alt darf die letzte bekannte Position beim Öffnen der Karte sein.
  static const Duration _maxPositionAge = Duration(minutes: 10);

  /// Abstände, in denen während eines Laufs neue Punkte gemessen werden.
  static const Duration _trackInterval = Duration(seconds: 2);
  static const int _trackDistanceInMeters = 5;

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

  /// Wie [requestAccess], verlangt aber den genauen Standort. Mit dem
  /// ungefähren lässt sich keine Strecke messen.
  Future<void> requestPreciseAccess() async {
    await requestAccess();
    if (await _isAccessImprecise()) {
      // Android bietet hier an, auf den genauen Standort umzustellen.
      await Geolocator.requestPermission();
      if (await _isAccessImprecise()) {
        throw const LocationRequestException(LocationErrorType.accessImprecise);
      }
    }
  }

  Future<bool> _isAccessImprecise() async =>
      await Geolocator.getLocationAccuracy() == LocationAccuracyStatus.reduced;

  /// Misst laufend die Position, bis niemand mehr zuhört.
  ///
  /// Mit einer [notification] geht die Messung auch bei gesperrtem Bildschirm
  /// weiter, denn dafür verlangt Android eine Benachrichtigung.
  ///
  /// Es kann immer nur eine Messung geben. Eine laufende muss beendet sein,
  /// bevor eine neue beginnt.
  Stream<TrackPoint> watchTrackPoints({TrackingNotification? notification}) {
    return Geolocator.getPositionStream(
          locationSettings: AndroidSettings(
            accuracy: LocationAccuracy.best,
            // Vor dem Lauf zählt jede Messung, damit die Position auch im
            // Stehen genauer wird.
            distanceFilter: notification == null ? 0 : _trackDistanceInMeters,
            intervalDuration: _trackInterval,
            foregroundNotificationConfig: notification == null
                ? null
                : ForegroundNotificationConfig(
                    notificationTitle: notification.title,
                    notificationText: notification.text,
                    notificationChannelName: notification.title,
                    enableWakeLock: true,
                    setOngoing: true,
                  ),
          ),
        )
        .map(
          (position) => TrackPoint(
            position: _mapPosition(position),
            recordedAt: position.timestamp,
            accuracyInMeters: position.accuracy,
          ),
        )
        .handleError(
          (Object error) => throw const LocationRequestException(
            LocationErrorType.serviceDisabled,
          ),
          test: (error) => error is LocationServiceDisabledException,
        );
  }

  /// Nutzt die letzte bekannte Position, damit die Karte ohne Wartezeit beim
  /// Standort beginnt. Ist sie zu alt, wird der Standort neu ermittelt.
  Future<GeoPosition> loadStartPosition() async {
    final position = await Geolocator.getLastKnownPosition();
    if (position != null &&
        DateTime.now().difference(position.timestamp) <= _maxPositionAge) {
      return _mapPosition(position);
    }
    return loadCurrentPosition();
  }

  /// Sind die Standortdienste ausgeschaltet, bietet Android an, sie
  /// einzuschalten.
  Future<GeoPosition> loadCurrentPosition() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: _timeLimit),
      );
      return _mapPosition(position);
    } on LocationServiceDisabledException {
      throw const LocationRequestException(LocationErrorType.serviceDisabled);
    }
  }

  GeoPosition _mapPosition(Position position) {
    return GeoPosition(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }
}
