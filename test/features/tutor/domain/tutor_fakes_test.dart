import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/tutor/domain/entities/learner_profile.dart';
import 'package:stufe/features/tutor/domain/entities/tutor_context.dart';
import 'package:stufe/features/tutor/domain/entities/tutor_message.dart';
import 'package:stufe/features/tutor/domain/entities/tutor_reply.dart';
import 'package:stufe/features/tutor/domain/entities/tutor_request.dart';
import 'package:stufe/features/tutor/domain/fakes/fake_learner_profile_source.dart';
import 'package:stufe/features/tutor/domain/fakes/in_memory_tutor_repository.dart';

const _reply = 'A test reply.';
const _chatId = '6f1c2b9e-3d4a-4f5b-8c6d-7e8f9a0b1c2d';

TutorRequest _request([String text = 'What does Ameise mean?']) => TutorRequest(
  chatId: _chatId,
  context: const TutorContext(),
  messages: [TutorMessage.user(text)],
);

void main() {
  test('Given the fake profile source, when loaded, then every field is '
      'unknown', () async {
    final profile = await const FakeLearnerProfileSource().load();

    expect(profile.requireValue, LearnerProfile.unknown);
  });

  test('Given a daily limit of 2, when one message is sent, then the reply '
      'says 1 is left', () async {
    final repo = InMemoryTutorRepository(reply: _reply, dailyLimit: 2);

    final reply = await repo.send(_request());

    expect(reply.requireValue.remainingToday, 1);
    expect(repo.sent, [_request()]);
  });

  test('Given the limit is used, when another message is sent, then it is '
      'limit_reached for the day', () async {
    final repo = InMemoryTutorRepository(reply: _reply, dailyLimit: 1);
    await repo.send(_request());

    final result = await repo.send(_request());

    final failure = (result as Err<TutorReply>).failure as TutorFailure;
    expect(failure.error, TutorErrorCode.limitReached);
    expect(failure.message, 'day');
  });

  test('Given no limit, when a message is sent, then remainingToday is '
      'null', () async {
    final repo = InMemoryTutorRepository(reply: _reply);

    final reply = await repo.send(_request());

    expect(reply.requireValue.remainingToday, isNull);
  });

  test('Given a message over 600 characters, when sent, then it is '
      'invalid_request and not counted', () async {
    final repo = InMemoryTutorRepository(reply: _reply, dailyLimit: 5);

    final result = await repo.send(_request('x' * 601));

    final failure = (result as Err<TutorReply>).failure as TutorFailure;
    expect(failure.error, TutorErrorCode.invalidRequest);
    expect(failure.message, 'messages[0].text');
    expect(repo.sent, isEmpty);
  });

  test('Given failNext is set, when two messages are sent, then only the '
      'first fails', () async {
    final repo = InMemoryTutorRepository(reply: _reply)
      ..failNext = TutorFailure(TutorErrorCode.modelOverloaded.wire, '');

    final first = await repo.send(_request());
    final second = await repo.send(_request());

    expect(
      ((first as Err<TutorReply>).failure as TutorFailure).error,
      TutorErrorCode.modelOverloaded,
    );
    expect(second, isA<Ok<TutorReply>>());
  });
}
