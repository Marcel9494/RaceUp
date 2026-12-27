import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../blocs/location/location_bloc.dart';
import '../../../../blocs/location/location_event.dart';
import '../../../../blocs/location/location_state.dart';
import '../../../../blocs/run/run_bloc.dart';
import '../../../../blocs/run/run_event.dart';
import '../../../../blocs/run/run_state.dart';
import '../../../../core/consts/google_maps_consts.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/map_style.dart';
import '../../../../core/utils/app_snack_bar.dart';
import '../../../../core/widgets/info_view.dart';
import '../../../../data/helper_models/geo_position.dart';
import '../../../../data/helper_models/home_tab.dart';
import '../../../../data/models/run.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/current_position_button.dart';
import '../widgets/run_info_card.dart';
import '../widgets/run_marker_icon.dart';

/// Weltkarte mit dem eigenen Standort und Läufen, die sich antippen lassen.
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
  String? _selectedRunId;

  /// Ob die Karte schon einmal zum eigenen Standort gesprungen ist.
  bool _isCentered = false;
  bool _areRunsRequested = false;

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
    final icon = await createRunMarkerIcon(devicePixelRatio);
    if (mounted) {
      setState(() => _runMarkerIcon = icon);
    }
  }

  LatLng _toLatLng(GeoPosition position) =>
      LatLng(position.latitude, position.longitude);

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
      _toLatLng(position),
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

  void _loadRuns(GeoPosition center) {
    if (!_areRunsRequested) {
      _areRunsRequested = true;
      context.read<RunBloc>().add(LoadRuns(center: center));
    }
  }

  void _onLocationStateChanged(BuildContext context, LocationState state) {
    switch (state) {
      case LocationInitial():
        _loadRuns(_defaultPosition);
      case LocationLoading():
        break;
      case LocationLoaded(:final position):
        _showPosition(position);
        _loadRuns(position);
      case LocationFailure(:final messageKey):
        _showError(messageKey);
    }
  }

  void _onRunStateChanged(BuildContext context, RunState state) {
    if (state is RunFailure) {
      _showError('world_map_runs_error');
    }
  }

  void _showError(String messageKey) {
    showAppSnackBar(
      context,
      message: AppLocalizations.of(context).translate(messageKey),
    );
  }

  void _selectRun(String? runId) {
    setState(() => _selectedRunId = runId);
  }

  Set<Marker> _buildRunMarkers(List<Run> runs) {
    final icon = _runMarkerIcon;
    if (icon == null) {
      return const {};
    }
    return {
      for (final run in runs)
        Marker(
          markerId: MarkerId(run.id),
          position: _toLatLng(run.route.first),
          icon: icon,
          anchor: const Offset(0.5, 0.5),
          consumeTapEvents: true,
          onTap: () => _selectRun(run.id),
        ),
    };
  }

  /// Jede Strecke besteht aus einer Linie und einem breiteren Schein darunter.
  Set<Polyline> _buildRunRoutes(List<Run> runs) {
    return {
      for (final run in runs)
        for (final isGlow in [true, false])
          Polyline(
            polylineId: PolylineId(isGlow ? '${run.id}-glow' : run.id),
            points: [for (final position in run.route) _toLatLng(position)],
            color: isGlow
                ? AppColors.accent.withValues(
                    alpha: run.id == _selectedRunId ? 0.4 : 0.2,
                  )
                : AppColors.accent,
            width: isGlow ? 14 : 5,
            zIndex: isGlow ? 0 : 1,
            startCap: Cap.roundCap,
            endCap: Cap.roundCap,
            jointType: JointType.round,
            consumeTapEvents: true,
            onTap: () => _selectRun(run.id),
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

    return BlocConsumer<RunBloc, RunState>(
      listener: _onRunStateChanged,
      builder: (context, runState) {
        final runs = runState is RunLoaded ? runState.runs : const <Run>[];

        return BlocConsumer<LocationBloc, LocationState>(
          listener: _onLocationStateChanged,
          builder: (context, locationState) => Stack(
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: _toLatLng(_defaultPosition),
                  zoom: _defaultZoom,
                ),
                style: darkMapStyle,
                // Hält das Google-Logo über der unteren Leiste.
                padding: EdgeInsets.only(bottom: bottomBarHeight),
                onMapCreated: _onMapCreated,
                onTap: (position) => _selectRun(null),
                markers: _buildRunMarkers(runs),
                polylines: _buildRunRoutes(runs),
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
                  runs,
                  isLocating: locationState is LocationLoading,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Button für den eigenen Standort und darunter der ausgewählte Lauf.
  Widget _buildOverlay(List<Run> runs, {required bool isLocating}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        CurrentPositionButton(
          isLoading: isLocating,
          onPressed: () =>
              context.read<LocationBloc>().add(const CurrentPositionRequested()),
        ),
        for (final run in runs)
          if (run.id == _selectedRunId) ...[
            const SizedBox(height: 16.0),
            RunInfoCard(run: run, onClosePressed: () => _selectRun(null)),
          ],
      ],
    );
  }
}
