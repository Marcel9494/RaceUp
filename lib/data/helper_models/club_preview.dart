import 'package:equatable/equatable.dart';

/// Kurzangaben zu einem Club, z. B. für die Anzeige in einem Profil.
class ClubPreview extends Equatable {
  final String id;
  final String name;

  const ClubPreview({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}
