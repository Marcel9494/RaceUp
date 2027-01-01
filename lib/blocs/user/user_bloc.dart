import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/user/locale_code.dart';
import '../../data/models/user.dart';
import '../../data/repositories/user_repository.dart';
import 'user_event.dart';
import 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final UserRepository userRepository;

  UserBloc({required this.userRepository}) : super(const UserInitial()) {
    on<LoadUser>(_onLoadUser);
    on<UpdateUserLanguage>(_onUpdateUserLanguage);
    on<CompleteTrackingHint>(_onCompleteTrackingHint);
  }

  Future<void> _onLoadUser(LoadUser event, Emitter<UserState> emit) async {
    emit(const UserLoading());
    try {
      final user = await userRepository.loadUser(event.userId);
      emit(
        UserLoaded(
          user: user.locale == null
              ? await _saveLocale(user, event.deviceLocale)
              : user,
        ),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const UserFailure());
    }
  }

  /// Das Land bleibt gleich, da es über die nationale Liga entscheidet.
  Future<void> _onUpdateUserLanguage(
    UpdateUserLanguage event,
    Emitter<UserState> emit,
  ) async {
    final currentState = state;
    if (currentState is! UserLoaded) {
      return;
    }
    final user = currentState.user;
    final locale = formatLocaleCode(
      Locale(event.languageCode, user.countryCode ?? event.deviceCountryCode),
    );
    emit(UserLoaded(user: await _saveLocale(user, locale)));
  }

  /// Gibt das Profil unverändert zurück, wenn das Speichern fehlschlägt.
  Future<User> _saveLocale(User user, String locale) async {
    try {
      await userRepository.updateLocale(user.id, locale);
      return user.copyWith(locale: locale);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      return user;
    }
  }

  Future<void> _onCompleteTrackingHint(
    CompleteTrackingHint event,
    Emitter<UserState> emit,
  ) async {
    final currentState = state;
    if (currentState is! UserLoaded) {
      return;
    }
    final user = currentState.user;
    // Der Benutzer kommt sofort weiter. Schlägt das Speichern fehl, sieht er
    // den Hinweis beim nächsten Start einfach noch einmal.
    emit(UserLoaded(user: user.copyWith(hasTrackingHintSeen: true)));
    try {
      await userRepository.markTrackingHintSeen(user.id);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }
}
