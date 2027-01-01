import 'package:equatable/equatable.dart';

sealed class AccountEvent extends Equatable {
  const AccountEvent();

  @override
  List<Object?> get props => [];
}

/// Beginnt, das Konto des angemeldeten Benutzers zu beobachten.
final class WatchAccount extends AccountEvent {
  const WatchAccount();
}

/// Fordert die Bestätigungsmails für eine neue E-Mail-Adresse an.
final class ChangeEmail extends AccountEvent {
  final String email;

  const ChangeEmail({required this.email});

  @override
  List<Object?> get props => [email];
}

/// Löscht das Konto mit allen Daten endgültig.
final class DeleteAccount extends AccountEvent {
  const DeleteAccount();
}
