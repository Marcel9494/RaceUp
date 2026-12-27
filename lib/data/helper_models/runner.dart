import 'package:equatable/equatable.dart';

/// Kurzangaben zu einem Läufer, z. B. für die Anzeige bei einem Lauf.
class Runner extends Equatable {
  final String id;
  final String name;

  const Runner({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}
