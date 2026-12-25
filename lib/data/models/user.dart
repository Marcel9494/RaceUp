import 'package:equatable/equatable.dart';

/// Profil eines Läufers aus der Tabelle `users`.
class User extends Equatable {
  final String id;
  final String firstName;
  final String? lastName;

  /// Sprache (ISO 639) und Land (ISO 3166-1), z. B. `de_AT`. Das Land ist
  /// relevant für die nationalen Ligen.
  final String? locale;

  /// Ob der Hinweis auf das automatische Lauftracking schon gezeigt wurde.
  final bool hasTrackingHintSeen;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.firstName,
    this.lastName,
    this.locale,
    required this.hasTrackingHintSeen,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String?,
      locale: json['locale'] as String?,
      hasTrackingHintSeen: json['has_tracking_hint_seen'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  User copyWith({String? locale, bool? hasTrackingHintSeen}) {
    return User(
      id: id,
      firstName: firstName,
      lastName: lastName,
      locale: locale ?? this.locale,
      hasTrackingHintSeen: hasTrackingHintSeen ?? this.hasTrackingHintSeen,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    firstName,
    lastName,
    locale,
    hasTrackingHintSeen,
    createdAt,
  ];
}
