import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/user_feedback.dart';
import '../../data/repositories/app_info_repository.dart';
import '../../data/repositories/feedback_repository.dart';
import 'feedback_event.dart';
import 'feedback_state.dart';

/// Sendet Feedback und Bug-Meldungen zusammen mit den Angaben zur App.
class FeedbackBloc extends Bloc<FeedbackEvent, FeedbackState> {
  final FeedbackRepository feedbackRepository;
  final AppInfoRepository appInfoRepository;

  FeedbackBloc({
    required this.feedbackRepository,
    required this.appInfoRepository,
  }) : super(const FeedbackInitial()) {
    on<SendFeedback>(_onSendFeedback);
  }

  Future<void> _onSendFeedback(
    SendFeedback event,
    Emitter<FeedbackState> emit,
  ) async {
    emit(const FeedbackLoading());
    try {
      final email = event.email.trim();
      await feedbackRepository.sendFeedback(
        UserFeedback(
          type: event.type,
          title: event.title.trim(),
          message: event.message.trim(),
          email: email.isEmpty ? null : email,
          appInfo: await appInfoRepository.loadAppInfo(),
        ),
      );
      emit(const FeedbackSuccess());
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const FeedbackFailure());
    }
  }
}
