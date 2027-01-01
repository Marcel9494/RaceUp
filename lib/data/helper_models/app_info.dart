import 'package:equatable/equatable.dart';

/// Installierte Version der App und das Gerät, auf dem sie läuft.
class AppInfo extends Equatable {
  /// Version aus der pubspec.yaml, z. B. 1.0.0.
  final String version;
  final String buildNumber;

  /// Name und Version des Betriebssystems.
  final String operatingSystem;

  const AppInfo({
    required this.version,
    required this.buildNumber,
    required this.operatingSystem,
  });

  @override
  List<Object?> get props => [version, buildNumber, operatingSystem];
}
