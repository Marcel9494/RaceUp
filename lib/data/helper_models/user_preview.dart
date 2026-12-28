import 'package:equatable/equatable.dart';

/// Kurzangaben zu einem Benutzer, z. B. für die Anzeige bei einem Lauf.
class UserPreview extends Equatable {
  final String id;

  /// Leer bei Gästen.
  final String name;

  const UserPreview({required this.id, required this.name});

  factory UserPreview.fromJson(Map<String, dynamic> json) {
    return UserPreview(id: json['id'] as String, name: json['name'] as String);
  }

  @override
  List<Object?> get props => [id, name];
}
