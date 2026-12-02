import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/learn/presentation/cubit/course_cubit.dart';
import 'package:stufe/features/practice/domain/entities/exercise_type.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/progress/domain/services/streak.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

import '../../helpers/fakes.dart';
import '../../helpers/session_driver.dart';

void main() {
  test('Given a fresh install, when each topic is practised from its guide, '
      'then the session runs to the end with only correct answers', () async {
    var app = await setUpApp();
    final topics = sl<CurriculumStore>().current.topics;
    final types = <ExerciseType>{};
    for (final t in topics) {
      await app.db.close();
      app = await setUpApp();
      // Learn → Topic → Guide: opening the guide unlocks its rule cards.
      await sl<CourseCubit>().markGuideOpened(t.id);
      final bloc = sl<SessionBloc>()
        ..add(SessionStarted(kind: SessionKind.topic, topicId: t.id));
      final r = await runSession(bloc);
      expect(r.done.emptyReason, isNull, reason: t.id);
      expect(r.exercises, isNotEmpty, reason: t.id);
      expect(r.done.summary.correctFirstTry, r.done.summary.firstAttempts);
      // The summary's XP is what the repository counts: graded first
      // attempts only, so the practice-only extras earn nothing.
      final stored = (await sl<StudyRepository>().xpTotal()).requireValue;
      expect(r.done.summary.xpEarned, stored, reason: t.id);
      expect(stored, greaterThan(0), reason: t.id);
      // A finished session on a fresh install starts the streak.
      expect(r.done.summary.streakDays, 1);
      expect(r.done.summary.milestones.first, const TodayCounts());
      types.addAll(r.exercises.map((e) => e.type));
      await bloc.close();
    }
    await app.db.close();
    // New items start at the bottom of the ladder; the transfer and builder
    // extras add the practice-only types.
    expect(
      types,
      containsAll([
        ExerciseType.genderRule,
        // E23 is not listed: its rule card rotates randomly between E23
        // and E06, and app sessions use an unseeded Rng.
        ExerciseType.capitalisation,
        ExerciseType.verbGroupSort,
        ExerciseType.sentenceBuilder,
        ExerciseType.translate,
      ]),
    );
  }, timeout: const Timeout(Duration(minutes: 3)));
}
