import 'package:equatable/equatable.dart';

/// Profil eines Läufers aus der Tabelle `users`.
class User extends Equatable {
  final String id;
  final String firstName;
  final String? lastName;

  /// Zweistelliger ISO-Code des Landes, z. B. `DE`. Relevant für die
  /// nationalen Ligen.
  final String? countryCode;

  /// Ob der Hinweis auf das automatische Lauftracking schon gezeigt wurde.
  final bool hasTrackingHintSeen;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.firstName,
    this.lastName,
    this.countryCode,
    required this.hasTrackingHintSeen,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String?,
      countryCode: json['country_code'] as String?,
      hasTrackingHintSeen: json['has_tracking_hint_seen'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  User copyWith({bool? hasTrackingHintSeen}) {
    return User(
      id: id,
      firstName: firstName,
      lastName: lastName,
      countryCode: countryCode,
      hasTrackingHintSeen: hasTrackingHintSeen ?? this.hasTrackingHintSeen,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    firstName,
    lastName,
    countryCode,
    hasTrackingHintSeen,
    createdAt,
  ];
}
