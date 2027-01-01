import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/blocs/feedback/feedback_bloc.dart';
import 'package:race_up/blocs/feedback/feedback_event.dart';
import 'package:race_up/blocs/feedback/feedback_state.dart';
import 'package:race_up/data/helper_models/feedback_type.dart';

import '../fakes/fake_app_info_repository.dart';
import '../fakes/fake_feedback_repository.dart';

void main() {
  const event = SendFeedback(
    type: FeedbackType.bugReport,
    title: ' Karte leer ',
    message: 'Die Karte bleibt grau.',
  );

  late FakeFeedbackRepository repository;
  late FeedbackBloc bloc;

  setUp(() {
    repository = FakeFeedbackRepository();
    bloc = FeedbackBloc(
      feedbackRepository: repository,
      appInfoRepository: FakeAppInfoRepository(),
    );
  });

  tearDown(() => bloc.close());

  test('sendet eine Meldung mit den Angaben zur App', () async {
    final expectation = expectLater(
      bloc.stream,
      emitsInOrder(const [FeedbackLoading(), FeedbackSuccess()]),
    );
    bloc.add(event);
    await expectation;

    expect(repository.sentFeedback.single.toJson(), {
      'type': 'bug_report',
      'title': 'Karte leer',
      'message': 'Die Karte bleibt grau.',
      'email': null,
      'app_version': '1.2.3+4',
      'operating_system': 'android 16',
    });
  });

  test('meldet, wenn das Senden fehlschlägt', () async {
    repository.hasError = true;
    final expectation = expectLater(
      bloc.stream,
      emitsInOrder(const [FeedbackLoading(), FeedbackFailure()]),
    );
    bloc.add(event);
    await expectation;
    expect(repository.sentFeedback, isEmpty);
  });
}
