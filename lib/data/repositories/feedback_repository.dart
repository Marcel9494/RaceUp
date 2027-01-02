import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_feedback.dart';

/// Legt Feedback und Bug-Meldungen als Issue in GitHub an.
///
/// Das übernimmt eine Edge Function, damit der GitHub-Token nicht in der App
/// steckt. In der Datenbank wird nichts gespeichert.
class FeedbackRepository {
  static const String _function = 'create-github-issue';

  Future<void> sendFeedback(UserFeedback feedback) async {
    await Supabase.instance.client.functions.invoke(
      _function,
      body: feedback.toJson(),
    );
  }
}
