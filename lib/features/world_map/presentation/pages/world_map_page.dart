import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../blocs/activity/activity_bloc.dart';
import '../../../../blocs/activity/activity_event.dart';
import '../../../../blocs/activity/activity_state.dart';
import '../../../../blocs/location/location_bloc.dart';
import '../../../../blocs/location/location_event.dart';
import '../../../../blocs/location/location_state.dart';
import '../../../../core/consts/google_maps_consts.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/map_style.dart';
import '../../../../core/utils/map/map_marker_icon.dart';
import '../../../../core/utils/map/map_route.dart';
import '../../../../core/utils/messages/app_snack_bar.dart';
import '../../../../core/widgets/info_view.dart';
import '../../../../data/helper_models/geo_position.dart';
import '../../../../data/helper_models/home_tab.dart';
import '../../../../data/models/activity.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/current_position_button.dart';
import '../widgets/run_info_card.dart';
import '../widgets/start_run_button.dart';

/// Weltkarte mit dem eigenen Standort und Aktivitäten zum Antippen.
///
/// Beginnt beim eigenen Standort. Ohne Zugriff darauf liegt Europa in der
/// Mitte, da die App zuerst in Deutschland, Österreich und der Schweiz
/// erscheint.
class WorldMapPage extends StatefulWidget {
  const WorldMapPage({super.key});

  @override
  State<WorldMapPage> createState() => _WorldMapPageState();
}

class _WorldMapPageState extends State<WorldMapPage> {
  static const GeoPosition _defaultPosition = GeoPosition(
    latitude: 48.0,
    longitude: 11.0,
  );
  static const double _defaultZoom = 2.0;
  static const double _currentPositionZoom = 14.0;

  GoogleMapController? _mapController;
  BitmapDescriptor? _runMarkerIcon;
  String? _selectedActivityId;

  /// Ob die Karte schon einmal zum eigenen Standort gesprungen ist.
  bool _isCentered = false;
  bool _areActivitiesRequested = false;

  @override
  void initState() {
    super.initState();
    if (isGoogleMapsConfigured) {
      context.read<LocationBloc>().add(const LocationAccessRequested());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (isGoogleMapsConfigured && _runMarkerIcon == null) {
      _loadRunMarkerIcon(MediaQuery.devicePixelRatioOf(context));
    }
  }

  Future<void> _loadRunMarkerIcon(double devicePixelRatio) async {
    final icon = await createMapMarkerIcon(
      icon: Icons.directions_run_rounded,
      color: AppColors.accent,
      devicePixelRatio: devicePixelRatio,
    );
    if (mounted) {
      setState(() => _runMarkerIcon = icon);
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    final locationState = context.read<LocationBloc>().state;
    // Die Position kann schon bekannt sein, bevor die Karte bereit ist.
    if (locationState is LocationLoaded) {
      _showPosition(locationState.position);
    }
  }

  void _showPosition(GeoPosition position) {
    final mapController = _mapController;
    if (mapController == null) {
      return;
    }
    final cameraUpdate = CameraUpdate.newLatLngZoom(
      toLatLng(position),
      _currentPositionZoom,
    );
    if (_isCentered) {
      mapController.animateCamera(cameraUpdate);
    } else {
      // Beim Öffnen soll die Karte direkt beim Standort beginnen.
      _isCentered = true;
      mapController.moveCamera(cameraUpdate);
    }
  }

  void _loadActivities(GeoPosition center) {
    if (!_areActivitiesRequested) {
      _areActivitiesRequested = true;
      context.read<ActivityBloc>().add(LoadActivities(center: center));
    }
  }

  void _onLocationStateChanged(BuildContext context, LocationState state) {
    switch (state) {
      case LocationInitial():
        _loadActivities(_defaultPosition);
      case LocationLoading():
        break;
      case LocationLoaded(:final position):
        _showPosition(position);
        _loadActivities(position);
      case LocationFailure(:final messageKey):
        _showError(messageKey);
    }
  }

  void _onActivityStateChanged(BuildContext context, ActivityState state) {
    if (state is ActivityFailure) {
      _showError('world_map_runs_error');
    }
  }

  void _showError(String messageKey) {
    showAppSnackBar(
      context,
      message: AppLocalizations.of(context).translate(messageKey),
    );
  }

  void _selectActivity(String? activityId) {
    setState(() => _selectedActivityId = activityId);
  }

  Set<Marker> _buildActivityMarkers(List<Activity> activities) {
    final icon = _runMarkerIcon;
    if (icon == null) {
      return const {};
    }
    return {
      for (final activity in activities)
        Marker(
          markerId: MarkerId(activity.id),
          position: toLatLng(activity.route.first),
          icon: icon,
          anchor: const Offset(0.5, 0.5),
          consumeTapEvents: true,
          onTap: () => _selectActivity(activity.id),
        ),
    };
  }

  Set<Polyline> _buildActivityRoutes(List<Activity> activities) {
    return {
      for (final activity in activities)
        ...createRoutePolylines(
          id: activity.id,
          route: activity.route,
          isHighlighted: activity.id == _selectedActivityId,
          onTap: () => _selectActivity(activity.id),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    if (!isGoogleMapsConfigured) {
      final t = AppLocalizations.of(context);

      return InfoView(
        icon: HomeTab.worldMap.icon,
        title: t.translate('world_map_unavailable_title'),
        description: t.translate('world_map_unavailable_description'),
      );
    }
    // Die untere Leiste liegt über der Karte.
    final bottomBarHeight = MediaQuery.paddingOf(context).bottom;

    return BlocConsumer<ActivityBloc, ActivityState>(
      listener: _onActivityStateChanged,
      builder: (context, activityState) {
        final activities = activityState is ActivityLoaded
            ? activityState.activities
            : const <Activity>[];

        return BlocConsumer<LocationBloc, LocationState>(
          listener: _onLocationStateChanged,
          builder: (context, locationState) => Stack(
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: toLatLng(_defaultPosition),
                  zoom: _defaultZoom,
                ),
                style: darkMapStyle,
                // Hält das Google-Logo über der unteren Leiste.
                padding: EdgeInsets.only(bottom: bottomBarHeight),
                onMapCreated: _onMapCreated,
                onTap: (position) => _selectActivity(null),
                markers: _buildActivityMarkers(activities),
                polylines: _buildActivityRoutes(activities),
                // Google Maps aktualisiert den Punkt auf der Karte selbst.
                myLocationEnabled: locationState.hasAccess,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                rotateGesturesEnabled: false,
                tiltGesturesEnabled: false,
              ),
              Positioned(
                left: 16.0,
                right: 16.0,
                // Lässt das Google-Logo am unteren Rand frei.
                bottom: bottomBarHeight + 32.0,
                child: _buildOverlay(
                  activities,
                  isLocating: locationState is LocationLoading,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Buttons für einen neuen Lauf und den eigenen Standort, darunter die
  /// ausgewählte Aktivität.
  Widget _buildOverlay(List<Activity> activities, {required bool isLocating}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Flexible(child: StartRunButton()),
            const SizedBox(width: 16.0),
            CurrentPositionButton(
              isLoading: isLocating,
              onPressed: () => context.read<LocationBloc>().add(
                const CurrentPositionRequested(),
              ),
            ),
          ],
        ),
        for (final activity in activities)
          if (activity.id == _selectedActivityId) ...[
            const SizedBox(height: 16.0),
            RunInfoCard(
              activity: activity,
              onClosePressed: () => _selectActivity(null),
            ),
          ],
      ],
    );
  }
}
