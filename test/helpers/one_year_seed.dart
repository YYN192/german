import 'package:drift/drift.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/srs/data/study_repository_impl.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/srs/domain/services/facet_unlocker.dart';

/// The day the benchmark pretends it is: one year after install.
final oneYearNow = DateTime.utc(2027, 10, 1, 8);
const _days = 365;

/// Fills the database with a realistic year of daily use (§ PERF_LOG):
/// a card for every facet of every schedulable item, 50–150 reviews a day,
/// one session a day, a few speech attempts a day, all items introduced,
/// all guides opened. Returns (cards, logs).
Future<(int, int)> seedOneYear(AppDatabase db) async {
  final rng = Rng(7);
  final c = sl<CurriculumStore>().current;
  final unlocker = sl<FacetUnlocker>();
  final cards = <StudyCard>[];
  for (final item in c.schedulableItems) {
    for (final facet in unlocker.allFacets(item)) {
      final review = rng.nextDouble() < 0.9;
      // ~10% due today or overdue, the rest spread over half a year.
      final dueInDays = rng.nextDouble() < 0.1
          ? -rng.nextInt(3)
          : 1 + rng.nextInt(180);
      cards.add(
        StudyCard(
          itemId: item.id,
          facet: facet,
          state: review ? CardState.review : CardState.learning,
          due: oneYearNow.add(
            Duration(days: dueInDays, minutes: rng.nextInt(600)),
          ),
          createdAt: oneYearNow.subtract(
            Duration(days: 1 + rng.nextInt(_days)),
          ),
          stability: review ? 1 + rng.nextDouble() * 200 : 0.5,
          difficulty: 2 + rng.nextDouble() * 7,
          reps: 1 + rng.nextInt(30),
          lapses: rng.nextDouble() < 0.02 ? 4 + rng.nextInt(4) : rng.nextInt(3),
          lastReview: oneYearNow.subtract(Duration(days: rng.nextInt(30))),
          lastExerciseType: 'E02',
        ),
      );
    }
  }
  await sl<StudyRepository>().saveCards(cards);

  var logs = 0;
  await db.batch((b) {
    for (var d = _days; d > 0; d--) {
      final day = oneYearNow.subtract(Duration(days: d));
      final sessionId = 'bench-$d';
      b.insert(
        db.sessions,
        SessionsCompanion.insert(
          id: sessionId,
          startedAt: day,
          kind: 'general',
          endedAt: Value(day.add(const Duration(minutes: 15))),
        ),
      );
      final n = 50 + rng.nextInt(101);
      for (var i = 0; i < n; i++) {
        final card = cards[rng.nextInt(cards.length)];
        final wrong = rng.nextDouble() < 0.12;
        b.insert(
          db.reviewLogs,
          StudyMappers.attemptRow(
            AttemptLog(
              itemId: card.itemId,
              cardId: card.id,
              exerciseType: 'E02',
              verdict: wrong ? Verdict.wrong : Verdict.correct,
              rating: wrong ? Rating.again : Rating.good,
              responseMs: 1000 + rng.nextInt(14000),
              reviewedAt: day.add(Duration(seconds: i * 7)),
              sessionId: sessionId,
              stateBefore: rng.nextDouble() < 0.85
                  ? CardState.review
                  : CardState.learning,
              firstAttempt: rng.nextDouble() < 0.95,
            ),
          ),
        );
        logs++;
      }
      for (var i = 0; i < 5; i++) {
        b.insert(
          db.speechAttempts,
          SpeechAttemptsCompanion.insert(
            itemId: cards[rng.nextInt(cards.length)].itemId,
            transcript: 'x',
            matched: rng.nextBool(),
            at: day.add(Duration(minutes: i)),
          ),
        );
      }
    }
    for (final item in c.schedulableItems) {
      b.insert(
        db.itemIntros,
        ItemIntrosCompanion.insert(
          itemId: item.id,
          introducedAt: oneYearNow.subtract(
            Duration(days: 1 + rng.nextInt(_days)),
          ),
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
    for (final t in c.topics) {
      b.insert(
        db.topicProgress,
        TopicProgressCompanion.insert(
          topicId: t.id,
          guideOpenedAt: Value(oneYearNow.subtract(const Duration(days: 300))),
        ),
      );
    }
  });
  return (cards.length, logs);
}
