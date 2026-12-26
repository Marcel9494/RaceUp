import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/blocs/onboarding/onboarding_bloc.dart';
import 'package:race_up/blocs/onboarding/onboarding_event.dart';
import 'package:race_up/blocs/onboarding/onboarding_state.dart';
import 'package:race_up/data/helper_models/onboarding_status.dart';
import 'package:race_up/data/repositories/onboarding_repository.dart';

class _FakeOnboardingRepository implements OnboardingRepository {
  final bool failsOnLoad;
  final bool failsOnSave;
  OnboardingStatus storedStatus;

  _FakeOnboardingRepository({
    this.failsOnLoad = false,
    this.failsOnSave = false,
    this.storedStatus = const OnboardingStatus(isCompleted: false),
  });

  @override
  Future<OnboardingStatus> loadOnboardingStatus() async {
    if (failsOnLoad) {
      throw Exception('Laden fehlgeschlagen');
    }
    return storedStatus;
  }

  @override
  Future<void> saveOnboardingStatus(OnboardingStatus onboardingStatus) async {
    if (failsOnSave) {
      throw Exception('Speichern fehlgeschlagen');
    }
    storedStatus = onboardingStatus;
  }
}

void main() {
  const openStatus = OnboardingStatus(isCompleted: false);
  const completedStatus = OnboardingStatus(isCompleted: true);

  Future<OnboardingBloc> createLoadedBloc(
    _FakeOnboardingRepository repository,
  ) async {
    final bloc = OnboardingBloc(onboardingRepository: repository);
    addTearDown(bloc.close);
    bloc.add(const LoadOnboarding());
    await bloc.stream.firstWhere((state) => state is OnboardingLoaded);
    return bloc;
  }

  test('lädt den gespeicherten Status', () async {
    final bloc = OnboardingBloc(
      onboardingRepository: _FakeOnboardingRepository(
        storedStatus: completedStatus,
      ),
    );
    addTearDown(bloc.close);

    final expectation = expectLater(
      bloc.stream,
      emitsInOrder(const [
        OnboardingLoading(),
        OnboardingLoaded(onboardingStatus: completedStatus),
      ]),
    );
    bloc.add(const LoadOnboarding());
    await expectation;
  });

  test('meldet einen Fehler beim Laden', () async {
    final bloc = OnboardingBloc(
      onboardingRepository: _FakeOnboardingRepository(failsOnLoad: true),
    );
    addTearDown(bloc.close);

    final expectation = expectLater(
      bloc.stream,
      emitsInOrder(const [OnboardingLoading(), OnboardingFailure()]),
    );
    bloc.add(const LoadOnboarding());
    await expectation;
  });

  test('merkt sich die aktuelle Seite', () async {
    final bloc = await createLoadedBloc(_FakeOnboardingRepository());

    final expectation = expectLater(
      bloc.stream,
      emits(
        const OnboardingLoaded(onboardingStatus: openStatus, currentPage: 2),
      ),
    );
    bloc.add(const ChangeOnboardingPage(page: 2));
    await expectation;
  });

  test('speichert den Abschluss', () async {
    final repository = _FakeOnboardingRepository();
    final bloc = await createLoadedBloc(repository);

    final expectation = expectLater(
      bloc.stream,
      emits(const OnboardingLoaded(onboardingStatus: completedStatus)),
    );
    bloc.add(const CompleteOnboarding());
    await expectation;
    expect(repository.storedStatus, completedStatus);
  });

  test('lässt den Benutzer trotz Speicherfehler weiter', () async {
    final bloc = await createLoadedBloc(
      _FakeOnboardingRepository(failsOnSave: true),
    );

    final expectation = expectLater(
      bloc.stream,
      emits(
        const OnboardingLoaded(
          onboardingStatus: completedStatus,
          hasSaveFailed: true,
        ),
      ),
    );
    bloc.add(const CompleteOnboarding());
    await expectation;
  });
}
