import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/features/practice/domain/services/auto_answer.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

import '../../helpers/fakes.dart';
import 'session_bloc_test.dart' show next, nextExercise;

final _now = DateTime.utc(2026, 10, 1, 8);

void main() {
  late StudyRepository repo;

  setUp(() async {
    await setUpApp(now: _now);
    repo = sl<StudyRepository>();
    // Only the seeded card: no new items today.
    await sl<SettingsCubit>().update((s) => s.copyWith(newItemsPerDay: 0));
    await repo.saveCards([
      StudyCard(
        itemId: 'noun-kind',
        facet: const GenderFacet(),
        state: CardState.review,
        due: _now.subtract(const Duration(hours: 1)),
        createdAt: DateTime.utc(2026, 8, 1),
        lastReview: DateTime.utc(2026, 9, 20),
        stability: 6,
        difficulty: 7,
        reps: 9,
        lapses: leechThreshold - 1,
      ),
    ]);
  });

  Future<SessionRunning> lapse(SessionBloc bloc) async {
    final s = await nextExercise(bloc);
    expect(s.exercise!.itemId, 'noun-kind');
    bloc.add(AnswerSubmitted(wrongAnswerFor(s.exercise!)));
    final fb = await next<SessionRunning>(
      bloc,
      (x) => x.phase == SessionPhase.feedback,
    );
    // Answers are saved on Continue; that is when the lapse is counted.
    bloc.add(const FeedbackContinued());
    return next<SessionRunning>(
      bloc,
      (x) => x.leech != null || x.entryKey != fb.entryKey,
    );
  }

  test('Given a card with 3 lapses, when it lapses a 4th time, then "Make '
      'it stick" appears once; a hook is saved and "Suspend for now" '
      'pauses the card', () async {
    final bloc = sl<SessionBloc>()..add(const SessionStarted());
    final after = await lapse(bloc);
    expect(after.leech, isNotNull);
    expect(after.leech!.display, 'das Kind');
    expect(after.leech!.ruleText, isNotNull);

    bloc.add(const LeechResolved(mnemonic: 'A KIND of child', suspend: true));
    await bloc.stream.firstWhere(
      (x) => x is! SessionRunning || x.leech == null,
    );
    final card = (await repo.cardsForItem('noun-kind')).requireValue.single;
    expect(card.lapses, leechThreshold);
    expect(card.suspended, isTrue);
    expect(card.leechPromptedAt, isNotNull);
    expect(
      (await repo.mnemonics()).requireValue['noun-kind'],
      'A KIND of child',
    );
    await bloc.close();
  });

  test('Given the sheet was shown before, when the card lapses again, then '
      'it is not shown a second time', () async {
    var bloc = sl<SessionBloc>()..add(const SessionStarted());
    await lapse(bloc);
    bloc.add(const LeechResolved());
    await bloc.stream.firstWhere(
      (x) => x is! SessionRunning || x.leech == null,
    );
    await bloc.close();

    // Make it due again and fail it once more.
    final card = (await repo.cardsForItem('noun-kind')).requireValue.single;
    await repo.saveCards([
      card.copyWith(
        state: CardState.review,
        due: _now.subtract(const Duration(minutes: 1)),
      ),
    ]);
    bloc = sl<SessionBloc>()..add(const SessionStarted());
    final after = await lapse(bloc);
    expect(after.leech, isNull);
    await bloc.close();
  });
}
