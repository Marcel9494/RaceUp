import 'package:flutter/widgets.dart';

import '../../data/helper_models/settings/distance_unit.dart';

/// Stellt allen Seiten die gewählte Einheit für Strecken bereit.
class DistanceUnitScope extends InheritedWidget {
  final DistanceUnit unit;

  const DistanceUnitScope({
    super.key,
    required this.unit,
    required super.child,
  });

  static DistanceUnit of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<DistanceUnitScope>()
            ?.unit ??
        DistanceUnit.kilometers;
  }

  @override
  bool updateShouldNotify(DistanceUnitScope oldWidget) {
    return unit != oldWidget.unit;
  }
}
