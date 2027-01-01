import 'package:equatable/equatable.dart';

sealed class FeedbackState extends Equatable {
  const FeedbackState();

  @override
  List<Object?> get props => [];
}

final class FeedbackInitial extends FeedbackState {
  const FeedbackInitial();
}

final class FeedbackLoading extends FeedbackState {
  const FeedbackLoading();
}

/// Die Nachricht wurde gesendet.
final class FeedbackSuccess extends FeedbackState {
  const FeedbackSuccess();
}

/// Die Nachricht konnte nicht gesendet werden.
final class FeedbackFailure extends FeedbackState {
  const FeedbackFailure();
}
