import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/srs/data/fsrs_scheduler_adapter.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/srs/domain/services/facet_unlocker.dart';
import 'package:stufe/features/srs/domain/usecases/srs_usecases.dart';

import '../../helpers/content_fixture.dart';

class _MockStudyRepository extends Mock implements StudyRepository {}

const _fail = StorageFailure('disk on fire');

/// The use cases with the repository mocked. FSRS, the unlocker and the
/// curriculum are pure, so they are the real ones.
void main() {
  final now = DateTime.utc(2026, 10, 1, 8);
  late Curriculum c;
  late _MockStudyRepository repo;
  late FakeClock clock;
  late FsrsSchedulerAdapter scheduler;
  const unlocker = FacetUnlocker(
    genderRuleTopicIds: {'gender_der', 'gender_die', 'gender_das'},
  );

  setUpAll(() async {
    c = await loadRealCurriculum();
    registerFallbackValue(<StudyCard>[]);
    registerFallbackValue(DateTime.utc(2026));
    registerFallbackValue(
      StudyCard(
        itemId: 'x',
        facet: const MeaningFacet(),
        state: CardState.learning,
        due: now,
        createdAt: now,
      ),
    );
    registerFallbackValue(
      AttemptLog(
        itemId: 'x',
        exerciseType: 'E01',
        verdict: Verdict.correct,
        responseMs: 0,
        reviewedAt: now,
      ),
    );
  });

  setUp(() {
    repo = _MockStudyRepository();
    clock = FakeClock(now);
    scheduler = FsrsSchedulerAdapter(enableFuzzing: false);
    when(() => repo.saveCards(any())).thenAnswer((_) async => const Ok(null));
    when(() => repo.saveReview(any(), any()))
        .thenAnswer((_) async => const Ok(null));
  });

  StudyCard card(String item, Facet facet) =>
      scheduler.newCard(item, facet, now);

  AttemptLog attempt(String type) => AttemptLog(
    itemId: '',
    exerciseType: type,
    verdict: Verdict.correct,
    responseMs: 4000,
    reviewedAt: now,
    sessionId: 's1',
  );

  /// What the repository holds for [UnlockFacets] to read.
  void holds({
    List<StudyCard> cards = const [],
    Set<String> introduced = const {},
    Set<String> guides = const {},
  }) {
    when(repo.allCards).thenAnswer((_) async => Ok(cards));
    when(repo.introducedItemIds).thenAnswer((_) async => Ok(introduced));
    when(repo.openedGuideTopicIds).thenAnswer((_) async => Ok(guides));
  }

  List<StudyCard> savedCards() =>
      verify(() => repo.saveCards(captureAny())).captured.single
          as List<StudyCard>;

  group('GetDueCards', () {
    test('Given a clock, then the repository is asked for cards due at its '
        'time', () async {
      when(() => repo.dueCards(any(), limit: any(named: 'limit')))
          .thenAnswer((_) async => const Ok([]));

      await GetDueCards(repo, clock)(limit: 5);

      verify(() => repo.dueCards(now, limit: 5)).called(1);
    });
  });

  group('RecordReview', () {
    Future<ReviewOutcome> review(StudyCard card, Rating rating) async =>
        (await RecordReview(repo, scheduler, clock)(
          card: card,
          rating: rating,
          attempt: attempt('E02'),
        )).requireValue;

    test('Given a new card rated good, then the saved card is rescheduled '
        '10 minutes later', () async {
      final outcome = await review(
        card('noun-kind', const MeaningFacet()),
        Rating.good,
      );

      expect(outcome.card.due, now.add(const Duration(minutes: 10)));
    });

    test(
      'Given a review, then the saved card remembers the exercise type',
      () async {
        final outcome = await review(
          card('noun-kind', const MeaningFacet()),
          Rating.good,
        );

        expect(outcome.card.lastExerciseType, 'E02');
      },
    );

    test('Given a review, then the log holds the card, rating, state before '
        'and session', () async {
      final before = card('noun-kind', const MeaningFacet());

      await review(before, Rating.good);

      final log =
          verify(() => repo.saveReview(any(), captureAny())).captured.single
              as AttemptLog;
      expect(
        (log.cardId, log.rating, log.stateBefore, log.sessionId),
        (before.id, Rating.good, CardState.learning, 's1'),
      );
    });

    StudyCard lapsing({int lapses = 3}) =>
        card('noun-kind', const MeaningFacet())
            .copyWith(
              lapses: lapses,
              state: CardState.review,
              stability: 5,
              difficulty: 5,
            )
            .copyWith(step: () => null, lastReview: now);

    test('Given a card lapsing a 4th time, then it becomes a leech', () async {
      final outcome = await review(lapsing(), Rating.again);

      expect((outcome.card.lapses, outcome.becameLeech), (4, true));
    });

    test('Given a card that is already a leech, when it lapses again, then '
        'it does not become a leech a second time', () async {
      final outcome = await review(lapsing(lapses: 4), Rating.again);

      expect(outcome.becameLeech, isFalse);
    });

    test('Given storage fails, then the review returns the failure', () async {
      when(() => repo.saveReview(any(), any()))
          .thenAnswer((_) async => const Err(_fail));

      final r = await RecordReview(repo, scheduler, clock)(
        card: card('noun-kind', const MeaningFacet()),
        rating: Rating.good,
        attempt: attempt('E02'),
      );

      expect(r, isA<Err<ReviewOutcome>>());
    });
  });

  group('UnlockFacets', () {
    UnlockFacets unlock() => UnlockFacets(repo, scheduler, unlocker, clock);

    test(
      'Given meaning in Review, then the production card is created',
      () async {
        final meaning = card(
          'noun-kind',
          const MeaningFacet(),
        ).copyWith(state: CardState.review);
        holds(cards: [meaning], introduced: {'noun-kind'});

        await unlock()(c, only: [c.item('noun-kind')!]);

        expect(savedCards().map((x) => x.id), ['noun-kind|production']);
      },
    );

    test('Given every unlocked card exists, then nothing is saved', () async {
      holds(
        cards: [card('noun-kind', const MeaningFacet())],
        introduced: {'noun-kind'},
      );

      await unlock()(c, only: [c.item('noun-kind')!]);

      verifyNever(() => repo.saveCards(any()));
    });

    test('Given the gender_die guide opened, then its rule unlocks', () async {
      holds(guides: {'gender_die'});

      final created = (await unlock()(c)).requireValue.map((x) => x.id);

      expect(created, contains('rule-die-suffixes|apply'));
    });

    test('Given the gender_die guide opened, then another guide\'s rule '
        'stays locked', () async {
      holds(guides: {'gender_die'});

      final created = (await unlock()(c)).requireValue.map((x) => x.id);

      expect(created, isNot(contains('rule-der-time|apply')));
    });

    test(
      'Given the cards cannot be read, then the failure is returned',
      () async {
        holds();
        when(repo.allCards).thenAnswer((_) async => const Err(_fail));

        expect(await unlock()(c), isA<Err<List<StudyCard>>>());
      },
    );
  });

  group('IntroduceItems', () {
    IntroduceItems introduce() => IntroduceItems(
      repo,
      UnlockFacets(repo, scheduler, unlocker, clock),
      clock,
    );

    setUp(() {
      when(() => repo.markIntroduced(any(), any()))
          .thenAnswer((_) async => const Ok(null));
      holds(introduced: {'noun-kind'});
    });

    test(
      'Given a noun, then it is marked introduced at the clock time',
      () async {
        await introduce()(c, [c.item('noun-kind')!]);

        verify(() => repo.markIntroduced('noun-kind', now)).called(1);
      },
    );

    test(
      'Given an introduced noun, then only its meaning card is created',
      () async {
        final created = (await introduce()(c, [
          c.item('noun-kind')!,
        ])).requireValue;

        expect(created.map((x) => x.id), ['noun-kind|meaning']);
      },
    );

    test('Given marking fails, then no card is created', () async {
      when(() => repo.markIntroduced(any(), any()))
          .thenAnswer((_) async => const Err(_fail));

      await introduce()(c, [c.item('noun-kind')!]);

      verifyNever(() => repo.saveCards(any()));
    });
  });

  group('GetLeeches', () {
    test('Given cards with 0, 4 and 6 lapses, then the leeches come worst '
        'first', () async {
      holds(
        cards: [
          card('a', const MeaningFacet()),
          card('b', const MeaningFacet()).copyWith(lapses: 4),
          card('c', const MeaningFacet()).copyWith(lapses: 6),
        ],
      );

      final leeches = (await GetLeeches(repo)()).requireValue;

      expect(leeches.map((x) => x.itemId), ['c', 'b']);
    });
  });

  group('MakeCardDueNow', () {
    void stored(StudyCard card) =>
        when(() => repo.cardsForItem(card.itemId))
            .thenAnswer((_) async => Ok([card]));

    test(
      'Given a gender card due in 9 days, then it is saved due now',
      () async {
        stored(
          card(
            'noun-kind',
            const GenderFacet(),
          ).copyWith(due: now.add(const Duration(days: 9))),
        );

        await MakeCardDueNow(repo, clock)('noun-kind', const GenderFacet());

        expect(savedCards().single.due, now);
      },
    );

    test('Given a card already due, then it counts as moved', () async {
      stored(card('noun-kind', const GenderFacet()));

      final moved = await MakeCardDueNow(repo, clock)(
        'noun-kind',
        const GenderFacet(),
      );

      expect(moved.requireValue, isTrue);
    });

    test('Given a card already due, then it is not saved again', () async {
      stored(card('noun-kind', const GenderFacet()));

      await MakeCardDueNow(repo, clock)('noun-kind', const GenderFacet());

      verifyNever(() => repo.saveCards(any()));
    });

    test('Given no card for that facet, then nothing moves', () async {
      stored(card('noun-kind', const MeaningFacet()));

      final moved = await MakeCardDueNow(repo, clock)(
        'noun-kind',
        const GenderFacet(),
      );

      expect(moved.requireValue, isFalse);
    });

    test('Given a suspended card, then nothing moves', () async {
      stored(card('noun-kind', const GenderFacet()).copyWith(suspended: true));

      final moved = await MakeCardDueNow(repo, clock)(
        'noun-kind',
        const GenderFacet(),
      );

      expect(moved.requireValue, isFalse);
    });
  });
}
