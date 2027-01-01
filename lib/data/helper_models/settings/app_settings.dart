import 'package:equatable/equatable.dart';

import 'distance_unit.dart';

/// Einstellungen, die nur auf diesem Gerät gelten.
class AppSettings extends Equatable {
  /// Gewählte Sprache (ISO 639) oder `null` für die Sprache des Geräts.
  final String? languageCode;
  final DistanceUnit distanceUnit;

  const AppSettings({
    this.languageCode,
    this.distanceUnit = DistanceUnit.kilometers,
  });

  AppSettings copyWith({String? languageCode, DistanceUnit? distanceUnit}) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      distanceUnit: distanceUnit ?? this.distanceUnit,
    );
  }

  @override
  List<Object?> get props => [languageCode, distanceUnit];
}
