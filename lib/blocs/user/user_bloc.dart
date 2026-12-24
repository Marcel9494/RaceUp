import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/user_repository.dart';
import 'user_event.dart';
import 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final UserRepository userRepository;

  UserBloc({required this.userRepository}) : super(const UserInitial()) {
    on<LoadUser>(_onLoadUser);
    on<CompleteTrackingHint>(_onCompleteTrackingHint);
  }

  Future<void> _onLoadUser(LoadUser event, Emitter<UserState> emit) async {
    emit(const UserLoading());
    try {
      emit(UserLoaded(user: await userRepository.loadUser(event.userId)));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const UserFailure());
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
