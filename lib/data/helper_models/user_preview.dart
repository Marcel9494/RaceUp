import 'package:equatable/equatable.dart';

/// Kurzangaben zu einem Benutzer, z. B. für die Anzeige bei einem Lauf.
class UserPreview extends Equatable {
  final String id;
  final String name;

  const UserPreview({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}
