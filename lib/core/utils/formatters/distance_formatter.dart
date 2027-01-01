import 'package:flutter/widgets.dart';

import '../../../data/helper_models/settings/distance_unit.dart';
import '../../../l10n/app_localizations.dart';
import '../../widgets/distance_unit_scope.dart';
import 'number_formatter.dart';
import 'run_formatter.dart';

/// Formatiert Strecken, Pace und Geschwindigkeit in der gewählten Einheit.
class DistanceFormatter {
  final AppLocalizations t;
  final DistanceUnit unit;

  const DistanceFormatter(this.t, this.unit);

  factory DistanceFormatter.of(BuildContext context) {
    return DistanceFormatter(
      AppLocalizations.of(context),
      DistanceUnitScope.of(context),
    );
  }

  /// Name der Einheit, z. B. Kilometer.
  String get unitName => t.translate(unit.nameKey);

  /// Abkürzung der Einheit, z. B. km.
  String get unitSymbol => t.translate(unit.symbolKey);

  /// Einheit der Pace, z. B. min/km.
  String get paceUnit {
    return t.translate('distance_unit_pace').replaceAll('{unit}', unitSymbol);
  }

  /// Formatiert eine Strecke mit ihrer Einheit, z. B. 8,2 km.
  String formatDistance(double distanceInMeters, {int decimalDigits = 1}) {
    return addUnit(formatValue(distanceInMeters, decimalDigits: decimalDigits));
  }

  /// Formatiert eine Strecke ohne ihre Einheit, z. B. 8,2.
  String formatValue(double distanceInMeters, {int decimalDigits = 1}) {
    return formatNumber(
      unit.fromMeters(distanceInMeters),
      t.locale,
      decimalDigits: decimalDigits,
    );
  }

  /// Ergänzt die Einheit hinter einer schon formatierten Strecke.
  String addUnit(String distance) {
    return t
        .translate('run_distance')
        .replaceAll('{distance}', distance)
        .replaceAll('{unit}', unitSymbol);
  }

  /// Formatiert die Pace mit ihrer Einheit, z. B. 5:30 min/km.
  String formatPace(Duration? pacePerKilometer) {
    return t
        .translate('run_pace')
        .replaceAll('{pace}', formatPaceValue(pacePerKilometer))
        .replaceAll('{unit}', paceUnit);
  }

  /// Formatiert die Pace ohne ihre Einheit, z. B. 5:30.
  String formatPaceValue(Duration? pacePerKilometer) {
    if (pacePerKilometer == null) {
      return '-';
    }
    final seconds =
        pacePerKilometer.inMicroseconds *
        unit.metersPerUnit /
        (Duration.microsecondsPerSecond * 1000.0);
    return formatDuration(Duration(seconds: seconds.round()));
  }

  /// Formatiert eine Geschwindigkeit in km/h, z. B. 11,4 km/h oder 7,1 mph.
  String formatSpeed(double kilometersPerHour) {
    return t
        .translate('run_speed')
        .replaceAll(
          '{speed}',
          formatNumber(
            unit.fromMeters(kilometersPerHour * 1000.0),
            t.locale,
            decimalDigits: 1,
          ),
        )
        .replaceAll('{unit}', t.translate(unit.speedKey));
  }
}
