import 'package:equatable/equatable.dart';

/// Position auf der Erde, unabhängig vom Anbieter der Karte.
class GeoPosition extends Equatable {
  final double latitude;
  final double longitude;

  const GeoPosition({required this.latitude, required this.longitude});

  @override
  List<Object?> get props => [latitude, longitude];
}
