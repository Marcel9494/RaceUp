import 'package:equatable/equatable.dart';

/// Installierte Version der App.
class AppInfo extends Equatable {
  /// Version aus der pubspec.yaml, z. B. 1.0.0.
  final String version;
  final String buildNumber;

  const AppInfo({required this.version, required this.buildNumber});

  @override
  List<Object?> get props => [version, buildNumber];
}
