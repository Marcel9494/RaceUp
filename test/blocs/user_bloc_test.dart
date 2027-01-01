import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/blocs/user/user_bloc.dart';
import 'package:race_up/blocs/user/user_event.dart';
import 'package:race_up/blocs/user/user_state.dart';

import '../fakes/fake_user_repository.dart';

void main() {
  late FakeUserRepository repository;
  late UserBloc bloc;

  setUp(() {
    repository = FakeUserRepository();
    bloc = UserBloc(userRepository: repository);
  });

  tearDown(() => bloc.close());

  Future<String?> loadLocale() async {
    bloc.add(const LoadUser(userId: 'user-1', deviceLocale: 'de_AT'));
    final state = await bloc.stream.firstWhere((state) => state is UserLoaded);
    return (state as UserLoaded).user.locale;
  }

  test('ergänzt ein fehlendes locale aus den Geräteeinstellungen', () async {
    expect(await loadLocale(), 'de_AT');
    expect(repository.locale, 'de_AT');
  });

  test('behält ein vorhandenes locale', () async {
    repository.locale = 'de_CH';
    expect(await loadLocale(), 'de_CH');
    expect(repository.locale, 'de_CH');
  });

  group('Sprache wechseln', () {
    Future<String?> changeLanguage() async {
      bloc.add(
        const UpdateUserLanguage(languageCode: 'en', deviceCountryCode: 'DE'),
      );
      final state = await bloc.stream.first;
      return (state as UserLoaded).user.locale;
    }

    test('behält das Land des Profils', () async {
      repository.locale = 'de_AT';
      await loadLocale();
      expect(await changeLanguage(), 'en_AT');
      expect(repository.locale, 'en_AT');
    });

    test('ergänzt ein fehlendes Land aus den Geräteeinstellungen', () async {
      repository.locale = 'de';
      await loadLocale();
      expect(await changeLanguage(), 'en_DE');
    });
  });
}
