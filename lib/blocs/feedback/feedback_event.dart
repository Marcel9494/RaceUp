import 'package:equatable/equatable.dart';

import '../../data/helper_models/feedback_type.dart';

sealed class FeedbackEvent extends Equatable {
  const FeedbackEvent();

  @override
  List<Object?> get props => [];
}

/// Sendet Feedback oder eine Bug-Meldung an die Entwickler.
final class SendFeedback extends FeedbackEvent {
  final FeedbackType type;
  final String title;
  final String message;

  const SendFeedback({
    required this.type,
    required this.title,
    required this.message,
  });

  @override
  List<Object?> get props => [type, title, message];
}
