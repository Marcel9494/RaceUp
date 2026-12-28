import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/styles/map_style.dart';
import '../../../../core/utils/map_route.dart';
import '../../../../data/helper_models/geo_position.dart';

/// Karte mit der bisher gelaufenen Strecke.
///
/// Folgt bis zum Ende des Laufs dem Benutzer und zeigt danach die ganze Strecke.
class RunRouteMap extends StatefulWidget {
  /// Enthält mindestens die aktuelle Position.
  final List<GeoPosition> route;
  final bool isFinished;

  const RunRouteMap({super.key, required this.route, required this.isFinished});

  @override
  State<RunRouteMap> createState() => _RunRouteMapState();
}

class _RunRouteMapState extends State<RunRouteMap> {
  static const double _zoom = 17.0;
  static const double _routePadding = 48.0;

  GoogleMapController? _mapController;

  @override
  void didUpdateWidget(RunRouteMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFinished != oldWidget.isFinished ||
        widget.route.last != oldWidget.route.last) {
      _updateCamera();
    }
  }

  void _updateCamera() {
    _mapController?.animateCamera(
      widget.isFinished
          ? CameraUpdate.newLatLngBounds(_createBounds(), _routePadding)
          : CameraUpdate.newLatLng(toLatLng(widget.route.last)),
    );
  }

  LatLngBounds _createBounds() {
    final latitudes = widget.route.map((position) => position.latitude);
    final longitudes = widget.route.map((position) => position.longitude);
    return LatLngBounds(
      southwest: LatLng(
        latitudes.reduce(math.min),
        longitudes.reduce(math.min),
      ),
      northeast: LatLng(
        latitudes.reduce(math.max),
        longitudes.reduce(math.max),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: toLatLng(widget.route.last),
        zoom: _zoom,
      ),
      style: darkMapStyle,
      onMapCreated: (controller) => _mapController = controller,
      polylines: createRoutePolylines(id: 'recording', route: widget.route),
      myLocationEnabled: !widget.isFinished,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
    );
  }
}
