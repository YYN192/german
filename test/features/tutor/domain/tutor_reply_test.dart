import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/tutor/domain/entities/tutor_reply.dart';

import '../../../helpers/tutor_fixtures.dart';

void main() {
  group('Given a response fixture', () {
    for (final f in tutorFixtures('responses')) {
      final expected = f.json['expect']! as Map<String, Object?>;
      test('${f.name}, when parsed, then it matches the contract', () {
        final result = TutorReply.parse(
          f.json['status']! as int,
          f.json['body'],
        );

        if (expected.containsKey('reply')) {
          expect(
            result.requireValue,
            TutorReply(
              text: expected['reply']! as String,
              remainingToday: expected['remainingToday'] as int?,
            ),
          );
        } else {
          final failure = (result as Err<TutorReply>).failure as TutorFailure;
          expect(failure.code, expected['code']);
          expect(failure.message, expected['detail'] ?? '');
        }
      });
    }
  });

  test('Given every server error code, then each has a fixture', () {
    final fixtures = tutorFixtures('responses').map((f) => f.name).toSet();

    final missing = TutorErrorCode.values
        .where((c) => c.status != null)
        .where((c) => !fixtures.contains('${c.wire}.json'));

    expect(missing, isEmpty);
  });

  test('Given a failure with an unknown code, then its error is '
      'unexpectedResponse', () {
    const failure = TutorFailure('database_down', '');

    expect(failure.error, TutorErrorCode.unexpectedResponse);
  });
}
