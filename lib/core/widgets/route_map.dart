import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../data/helper_models/geo_position.dart';
import '../styles/app_colors.dart';
import '../styles/map_style.dart';
import '../utils/map/map_camera.dart';
import '../utils/map/map_marker_icon.dart';
import '../utils/map/map_route.dart';

/// Karte mit der Strecke eines Laufs.
///
/// Folgt während des Laufs dem Benutzer. Danach zeigt sie die ganze Strecke
/// mit Start und Ziel.
class RouteMap extends StatefulWidget {
  /// Enthält mindestens eine Position.
  final List<GeoPosition> route;
  final bool isFinished;

  /// Unbewegliche Karte für Listen, die nicht auf Gesten reagiert.
  final bool isPreview;

  const RouteMap({super.key, required this.route, required this.isFinished})
    : isPreview = false;

  const RouteMap.preview({super.key, required this.route})
    : isFinished = true,
      isPreview = true;

  @override
  State<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends State<RouteMap> {
  static const double _followZoom = 17.0;
  static const double _routePadding = 48.0;
  static const double _previewRoutePadding = 16.0;

  GoogleMapController? _mapController;
  BitmapDescriptor? _startIcon;
  BitmapDescriptor? _finishIcon;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_startIcon == null) {
      _loadMarkerIcons(MediaQuery.devicePixelRatioOf(context));
    }
  }

  @override
  void didUpdateWidget(RouteMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFinished != oldWidget.isFinished ||
        widget.route.last != oldWidget.route.last) {
      _updateCamera();
    }
  }

  Future<void> _loadMarkerIcons(double devicePixelRatio) async {
    final startIcon = await createMapMarkerIcon(
      icon: Icons.play_arrow_rounded,
      color: AppColors.accent,
      devicePixelRatio: devicePixelRatio,
    );
    final finishIcon = await createMapMarkerIcon(
      icon: Icons.flag_rounded,
      color: AppColors.text,
      devicePixelRatio: devicePixelRatio,
    );
    if (mounted) {
      setState(() {
        _startIcon = startIcon;
        _finishIcon = finishIcon;
      });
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

  CameraPosition _createInitialCameraPosition(Size size) {
    if (!widget.isFinished) {
      return CameraPosition(
        target: toLatLng(widget.route.last),
        zoom: _followZoom,
      );
    }
    final camera = fitRoute(
      widget.route,
      size: size,
      padding: widget.isPreview ? _previewRoutePadding : _routePadding,
    );
    return CameraPosition(
      target: toLatLng(camera.center),
      // Die Vorschau kennt nur ganze Zoomstufen. Abgerundet bleibt die Strecke
      // vollständig sichtbar.
      zoom: widget.isPreview ? camera.zoom.floorToDouble() : camera.zoom,
    );
  }

  Set<Marker> _buildMarkers() {
    final startIcon = _startIcon;
    final finishIcon = _finishIcon;
    if (!widget.isFinished || startIcon == null || finishIcon == null) {
      return const {};
    }
    return {
      _buildMarker('start', widget.route.first, startIcon),
      _buildMarker('finish', widget.route.last, finishIcon),
    };
  }

  Marker _buildMarker(String id, GeoPosition position, BitmapDescriptor icon) {
    return Marker(
      markerId: MarkerId(id),
      position: toLatLng(position),
      icon: icon,
      anchor: const Offset(0.5, 0.5),
      consumeTapEvents: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isInteractive = !widget.isPreview;

    return IgnorePointer(
      ignoring: widget.isPreview,
      child: LayoutBuilder(
        builder: (context, constraints) => GoogleMap(
          initialCameraPosition: _createInitialCameraPosition(
            constraints.biggest,
          ),
          style: darkMapStyle,
          onMapCreated: (controller) => _mapController = controller,
          markers: _buildMarkers(),
          polylines: createRoutePolylines(id: 'route', route: widget.route),
          // Zeigt unter Android nur ein Bild der Karte und braucht dadurch in
          // Listen viel weniger Leistung.
          liteModeEnabled: widget.isPreview,
          myLocationEnabled: !widget.isFinished,
          myLocationButtonEnabled: false,
          mapToolbarEnabled: isInteractive,
          zoomControlsEnabled: false,
          zoomGesturesEnabled: isInteractive,
          scrollGesturesEnabled: isInteractive,
          rotateGesturesEnabled: false,
          tiltGesturesEnabled: false,
        ),
      ),
    );
  }
}
