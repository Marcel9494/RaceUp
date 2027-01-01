/// Art der Nachricht an die Entwickler.
enum FeedbackType {
  feedback(
    databaseValue: 'feedback',
    titleKey: 'feedback_title',
    descriptionKey: 'feedback_description',
    sentMessageKey: 'feedback_sent',
  ),
  bugReport(
    databaseValue: 'bug_report',
    titleKey: 'feedback_bug_report_title',
    descriptionKey: 'feedback_bug_report_description',
    sentMessageKey: 'feedback_bug_report_sent',
  );

  /// Wert der Spalte `type` in der Datenbank.
  final String databaseValue;

  // Übersetzungsschlüssel der Texte auf der Feedback-Seite.
  final String titleKey;
  final String descriptionKey;
  final String sentMessageKey;

  const FeedbackType({
    required this.databaseValue,
    required this.titleKey,
    required this.descriptionKey,
    required this.sentMessageKey,
  });
}
