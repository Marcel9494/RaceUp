import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../blocs/location/location_bloc.dart';
import '../../../../blocs/location/location_event.dart';
import '../../../../blocs/location/location_state.dart';
import '../../../../core/consts/google_maps_consts.dart';
import '../../../../core/styles/map_style.dart';
import '../../../../core/utils/app_snack_bar.dart';
import '../../../../core/widgets/info_view.dart';
import '../../../../data/helper_models/home_tab.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/current_position_button.dart';

/// Weltkarte mit dem eigenen Standort, auf der später Läufe und Clubs
/// angezeigt werden.
class WorldMapPage extends StatefulWidget {
  const WorldMapPage({super.key});

  @override
  State<WorldMapPage> createState() => _WorldMapPageState();
}

class _WorldMapPageState extends State<WorldMapPage> {
  /// Zu Beginn liegt Europa in der Mitte, da die App zuerst in Deutschland,
  /// Österreich und der Schweiz erscheint.
  static const CameraPosition _initialCameraPosition = CameraPosition(
    target: LatLng(48.0, 11.0),
    zoom: 2.0,
  );
  static const double _currentPositionZoom = 15.0;

  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    if (isGoogleMapsConfigured) {
      context.read<LocationBloc>().add(const LocationAccessRequested());
    }
  }

  void _onLocationStateChanged(BuildContext context, LocationState state) {
    if (state is LocationLoaded) {
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(state.position.latitude, state.position.longitude),
          _currentPositionZoom,
        ),
      );
    } else if (state is LocationFailure) {
      showAppSnackBar(
        context,
        message: AppLocalizations.of(context).translate(state.messageKey),
      );
    }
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
    return BlocConsumer<LocationBloc, LocationState>(
      listener: _onLocationStateChanged,
      builder: (context, state) => Stack(
        children: [
          GoogleMap(
            initialCameraPosition: _initialCameraPosition,
            style: darkMapStyle,
            onMapCreated: (controller) => _mapController = controller,
            // Google Maps aktualisiert den Punkt auf der Karte selbst.
            myLocationEnabled: state.hasAccess,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            rotateGesturesEnabled: false,
            tiltGesturesEnabled: false,
          ),
          Positioned(
            right: 16.0,
            bottom: 16.0,
            child: CurrentPositionButton(
              isLoading: state is LocationLoading,
              onPressed: () => context.read<LocationBloc>().add(
                const CurrentPositionRequested(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
