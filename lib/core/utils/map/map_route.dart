import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../data/helper_models/geo_position.dart';
import '../../styles/app_colors.dart';

LatLng toLatLng(GeoPosition position) =>
    LatLng(position.latitude, position.longitude);

/// Zeichnet eine Strecke auf der Karte, als Linie mit einem breiteren Schein
/// darunter.
Set<Polyline> createRoutePolylines({
  required String id,
  required List<GeoPosition> route,
  bool isHighlighted = false,
  void Function()? onTap,
}) {
  final points = [for (final position in route) toLatLng(position)];
  return {
    for (final isGlow in [true, false])
      Polyline(
        polylineId: PolylineId(isGlow ? '$id-glow' : id),
        points: points,
        color: isGlow
            ? AppColors.accent.withValues(alpha: isHighlighted ? 0.4 : 0.2)
            : AppColors.accent,
        width: isGlow ? 14 : 5,
        zIndex: isGlow ? 0 : 1,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
        jointType: JointType.round,
        consumeTapEvents: onTap != null,
        onTap: onTap,
      ),
  };
}
