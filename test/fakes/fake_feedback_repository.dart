import 'package:race_up/data/models/user_feedback.dart';
import 'package:race_up/data/repositories/feedback_repository.dart';

/// Sammelt das Feedback, statt es an Supabase zu senden.
class FakeFeedbackRepository implements FeedbackRepository {
  final List<UserFeedback> sentFeedback = [];

  /// Lässt das nächste Senden fehlschlagen.
  bool hasError = false;

  @override
  Future<void> sendFeedback(UserFeedback feedback) async {
    if (hasError) {
      hasError = false;
      throw Exception('Keine Verbindung');
    }
    sentFeedback.add(feedback);
  }
}
