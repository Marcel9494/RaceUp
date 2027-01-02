/// Art der Nachricht an die Entwickler.
enum FeedbackType {
  feedback(
    apiValue: 'feedback',
    titleKey: 'feedback_title',
    messageLabelKey: 'feedback_message',
    messageHintKey: 'feedback_message_hint',
    sentMessageKey: 'feedback_sent',
  ),
  bugReport(
    apiValue: 'bug_report',
    titleKey: 'feedback_bug_report_title',
    messageLabelKey: 'feedback_bug_report_message',
    messageHintKey: 'feedback_bug_report_message_hint',
    sentMessageKey: 'feedback_bug_report_sent',
  );

  /// Bestimmt den Meilenstein und das Label des Issues in GitHub.
  final String apiValue;

  // Übersetzungsschlüssel der Texte auf der Feedback-Seite.
  final String titleKey;
  final String messageLabelKey;
  final String messageHintKey;
  final String sentMessageKey;

  const FeedbackType({
    required this.apiValue,
    required this.titleKey,
    required this.messageLabelKey,
    required this.messageHintKey,
    required this.sentMessageKey,
  });
}
