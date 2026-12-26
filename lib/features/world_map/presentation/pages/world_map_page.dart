import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/consts/google_maps_consts.dart';
import '../../../../core/styles/map_style.dart';
import '../../../../core/widgets/info_view.dart';
import '../../../../data/helper_models/home_tab.dart';
import '../../../../l10n/app_localizations.dart';

/// Weltkarte, auf der später Läufe und Clubs angezeigt werden.
class WorldMapPage extends StatelessWidget {
  /// Zu Beginn liegt Europa in der Mitte, da die App zuerst in Deutschland,
  /// Österreich und der Schweiz erscheint.
  static const CameraPosition _initialCameraPosition = CameraPosition(
    target: LatLng(48.0, 11.0),
    zoom: 2.0,
  );

  const WorldMapPage({super.key});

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
    return const GoogleMap(
      initialCameraPosition: _initialCameraPosition,
      style: darkMapStyle,
      zoomControlsEnabled: false,
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
    );
  }
}
