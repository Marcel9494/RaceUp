import 'package:equatable/equatable.dart';

/// Texte der Benachrichtigung, die Android während eines Laufs anzeigt.
class TrackingNotification extends Equatable {
  final String title;
  final String text;

  const TrackingNotification({required this.title, required this.text});

  @override
  List<Object?> get props => [title, text];
}
