import 'package:equatable/equatable.dart';

import '../helper_models/app_info.dart';
import '../helper_models/feedback_type.dart';

/// Feedback oder Bug-Meldung eines Benutzers aus der Tabelle `user_feedback`.
///
/// Wer sie gesendet hat und wann, ergänzt die Datenbank.
class UserFeedback extends Equatable {
  final FeedbackType type;
  final String title;
  final String message;

  /// Adresse für Rückfragen. Nur bei Gästen gesetzt, sonst gilt die des Kontos.
  final String? email;
  final AppInfo appInfo;

  const UserFeedback({
    required this.type,
    required this.title,
    required this.message,
    this.email,
    required this.appInfo,
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type.databaseValue,
      'title': title,
      'message': message,
      'email': email,
      'app_version': '${appInfo.version}+${appInfo.buildNumber}',
      'operating_system': appInfo.operatingSystem,
    };
  }

  @override
  List<Object?> get props => [type, title, message, email, appInfo];
}
