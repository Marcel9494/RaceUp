import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_feedback.dart';

/// Sendet Feedback und Bug-Meldungen an die Entwickler.
///
/// Benutzer dürfen nur neue Nachrichten anlegen und keine lesen.
class FeedbackRepository {
  static const String _table = 'user_feedback';

  Future<void> sendFeedback(UserFeedback feedback) async {
    await Supabase.instance.client.from(_table).insert(feedback.toJson());
  }
}
