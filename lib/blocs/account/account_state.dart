import 'package:equatable/equatable.dart';

import '../../data/helper_models/auth_account.dart';

/// Aktion, zu der ein [AccountLoading] oder [AccountFailure] gehört.
enum AccountAction { emailChange, deletion }

sealed class AccountState extends Equatable {
  /// `null`, wenn niemand angemeldet ist.
  final AuthAccount? account;

  const AccountState(this.account);

  @override
  List<Object?> get props => [account];
}

/// Es ist niemand angemeldet.
final class AccountInitial extends AccountState {
  const AccountInitial() : super(null);
}

final class AccountLoaded extends AccountState {
  const AccountLoaded(AuthAccount super.account);
}

/// Eine Änderung am Konto läuft.
final class AccountLoading extends AccountState {
  final AccountAction action;

  const AccountLoading(super.account, this.action);

  @override
  List<Object?> get props => [account, action];
}

/// Die Änderung ist fehlgeschlagen, das Konto ist unverändert.
final class AccountFailure extends AccountState {
  final AccountAction action;

  /// Übersetzungsschlüssel der Fehlermeldung.
  final String messageKey;

  const AccountFailure(super.account, this.action, this.messageKey);

  @override
  List<Object?> get props => [account, action, messageKey];
}
