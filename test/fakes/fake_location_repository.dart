import 'dart:async';

import 'package:race_up/data/helper_models/exceptions/location_request_exception.dart';
import 'package:race_up/data/helper_models/geo_position.dart';
import 'package:race_up/data/helper_models/recording/track_point.dart';
import 'package:race_up/data/helper_models/recording/tracking_notification.dart';
import 'package:race_up/data/repositories/location_repository.dart';

/// Ersetzt den Standort des Geräts in den Tests.
class FakeLocationRepository implements LocationRepository {
  static const GeoPosition position = GeoPosition(
    latitude: 48.4,
    longitude: 10.0,
  );

  final StreamController<TrackPoint> trackPoints =
      StreamController<TrackPoint>.broadcast();

  /// Benachrichtigung der letzten Messung.
  TrackingNotification? notification;

  LocationErrorType? accessError;
  LocationErrorType? positionError;

  @override
  Future<void> requestAccess() async {
    final error = accessError;
    if (error != null) {
      throw LocationRequestException(error);
    }
  }

  @override
  Future<void> requestPreciseAccess() => requestAccess();

  @override
  Future<GeoPosition> loadStartPosition() => loadCurrentPosition();

  @override
  Future<GeoPosition> loadCurrentPosition() async {
    final error = positionError;
    if (error != null) {
      throw LocationRequestException(error);
    }
    return position;
  }

  @override
  Stream<TrackPoint> watchTrackPoints({TrackingNotification? notification}) {
    this.notification = notification;
    return trackPoints.stream;
  }
}
