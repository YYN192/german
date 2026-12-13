import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/tutor/domain/entities/learner_profile.dart';
import 'package:stufe/features/tutor/domain/entities/tutor_context.dart';
import 'package:stufe/features/tutor/domain/entities/tutor_message.dart';
import 'package:stufe/features/tutor/domain/entities/tutor_request.dart';

import '../../../helpers/tutor_fixtures.dart';

void main() {
  group('Given a valid request fixture', () {
    for (final f in tutorFixtures('requests/valid')) {
      test('${f.name}, when parsed and written again, then nothing is '
          'lost', () {
        final parsed = TutorRequest.parse(f.json['request']).requireValue;

        final again = TutorRequest.parse(parsed.toJson());

        expect(again.requireValue, parsed);
      });
    }
  });

  group('Given a rejected request fixture', () {
    for (final f in tutorFixtures('requests/invalid')) {
      final expected = f.json['expect']! as Map<String, Object?>;
      test('${f.name}, when parsed, then it is ${expected['code']} at '
          '${expected['field']}', () {
        final result = TutorRequest.parse(f.json['request']);

        final failure = (result as Err<TutorRequest>).failure as TutorFailure;
        expect(failure.code, expected['code']);
        expect(failure.message, expected['field']);
      });
    }
  });

  test('Given the full-context fixture, when written again, then the JSON '
      'is the same', () {
    final fixture = tutorFixtures('requests/valid')
        .singleWhere((f) => f.name == 'full_context.json')
        .json['request'];

    final json = TutorRequest.parse(fixture).requireValue.toJson();

    expect(const DeepCollectionEquality().equals(json, fixture), isTrue);
  });

  test('Given the unknown profile, when written, then the context is '
      'empty', () {
    const request = TutorRequest(
      chatId: '6f1c2b9e-3d4a-4f5b-8c6d-7e8f9a0b1c2d',
      context: TutorContext(),
      messages: [TutorMessage.user('Hi')],
    );

    final json = request.toJson();

    expect(json['context'], isEmpty);
    expect(TutorRequest.parse(json).requireValue, request);
  });

  test('Given a letter-name mistake and level A1+, when written, then they '
      'use the contract values', () {
    const request = TutorRequest(
      chatId: '6f1c2b9e-3d4a-4f5b-8c6d-7e8f9a0b1c2d',
      context: TutorContext(
        profile: LearnerProfile(level: CefrLevel.a1Plus),
        missed: [
          MissedItem(
            itemId: 'noun-ameise',
            lemma: 'Ameise',
            kind: MistakeKind.letterName,
          ),
        ],
      ),
      messages: [TutorMessage.user('Hi')],
    );

    final context = request.toJson()['context']! as Map<String, Object?>;

    expect(context['level'], 'A1+');
    expect(
      ((context['missed']! as List).single as Map<String, Object?>)['kind'],
      'name',
    );
  });
}
