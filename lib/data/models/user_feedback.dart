import 'package:equatable/equatable.dart';

import '../helper_models/app_info.dart';
import '../helper_models/feedback_type.dart';

/// Feedback oder Bug-Meldung eines Benutzers. Wird zu einem Issue in GitHub.
class UserFeedback extends Equatable {
  final FeedbackType type;
  final String title;
  final String message;
  final AppInfo appInfo;

  const UserFeedback({
    required this.type,
    required this.title,
    required this.message,
    required this.appInfo,
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type.apiValue,
      'title': title,
      'message': message,
      'app_version': '${appInfo.version}+${appInfo.buildNumber}',
    };
  }

  @override
  List<Object?> get props => [type, title, message, appInfo];
}
