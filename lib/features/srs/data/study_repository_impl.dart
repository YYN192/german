import 'package:drift/drift.dart';

import 'package:stufe/core/result/result.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/progress/domain/services/streak.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/facet.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

/// Row ⇄ entity mapping for study cards and attempts (drift types never
/// leave the data layer).
abstract final class StudyMappers {
  static StudyCard card(StudyCardRow r) => StudyCard(
    itemId: r.itemId,
    facet: Facet.parse(r.facetKey),
    state: CardState.values[r.state],
    due: r.due.toUtc(),
    createdAt: r.createdAt.toUtc(),
    stability: r.stability,
    difficulty: r.difficulty,
    step: r.step,
    lastReview: r.lastReview?.toUtc(),
    lapses: r.lapses,
    reps: r.reps,
    suspended: r.suspended,
    lastExerciseType: r.lastExerciseType,
    leechPromptedAt: r.leechPromptedAt?.toUtc(),
  );

  static StudyCardsCompanion cardRow(StudyCard c) => StudyCardsCompanion(
    id: Value(c.id),
    itemId: Value(c.itemId),
    facetKey: Value(c.facet.key),
    state: Value(c.state.index),
    due: Value(c.due.toUtc()),
    stability: Value(c.stability),
    difficulty: Value(c.difficulty),
    step: Value(c.step),
    lastReview: Value(c.lastReview?.toUtc()),
    lapses: Value(c.lapses),
    reps: Value(c.reps),
    suspended: Value(c.suspended),
    lastExerciseType: Value(c.lastExerciseType),
    createdAt: Value(c.createdAt.toUtc()),
    leechPromptedAt: Value(c.leechPromptedAt?.toUtc()),
  );

  static AttemptLog attempt(ReviewLogRow r) => AttemptLog(
    id: r.id,
    cardId: r.cardId,
    itemId: r.itemId,
    rating: r.rating == null ? null : Rating.values[r.rating!],
    exerciseType: r.exerciseType,
    verdict: Verdict.values.byName(r.evaluation),
    responseMs: r.responseMs,
    reviewedAt: r.reviewedAt.toUtc(),
    sessionId: r.sessionId,
    stateBefore: r.stateBefore == null
        ? null
        : CardState.values[r.stateBefore!],
    firstAttempt: r.firstAttempt,
  );

  static ReviewLogsCompanion attemptRow(AttemptLog l) => ReviewLogsCompanion(
    id: l.id == null ? const Value.absent() : Value(l.id!),
    cardId: Value(l.cardId),
    itemId: Value(l.itemId),
    rating: Value(l.rating?.index),
    exerciseType: Value(l.exerciseType),
    evaluation: Value(l.verdict.name),
    responseMs: Value(l.responseMs),
    reviewedAt: Value(l.reviewedAt.toUtc()),
    sessionId: Value(l.sessionId),
    stateBefore: Value(l.stateBefore?.index),
    firstAttempt: Value(l.firstAttempt),
  );

  static StudySession session(SessionRow r) => StudySession(
    id: r.id,
    kind: SessionKind.values.byName(r.kind),
    startedAt: r.startedAt.toUtc(),
    endedAt: r.endedAt?.toUtc(),
    itemsDone: r.itemsDone,
    correctFirstTry: r.correctFirstTry,
  );
}

final class StudyRepositoryImpl implements StudyRepository {
  StudyRepositoryImpl(this._db);

  final AppDatabase _db;

  Future<Result<T>> _guard<T>(Future<T> Function() body) async {
    try {
      return Ok(await body());
    } on Exception catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<StudyCard>>> allCards() => _guard(() async {
    final rows = await _db.select(_db.studyCards).get();
    return rows.map(StudyMappers.card).toList();
  });

  @override
  Future<Result<List<StudyCard>>> cardsForItem(String itemId) =>
      _guard(() async {
        final rows = await (_db.select(
          _db.studyCards,
        )..where((t) => t.itemId.equals(itemId))).get();
        return rows.map(StudyMappers.card).toList();
      });

  @override
  Future<Result<List<StudyCard>>> dueCards(DateTime nowUtc, {int? limit}) =>
      _guard(() async {
        final query = _db.select(_db.studyCards)
          ..where(
            (t) =>
                t.suspended.equals(false) &
                t.due.isSmallerOrEqualValue(nowUtc.toUtc()),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.due)]);
        if (limit != null) {
          query.limit(limit);
        }
        final rows = await query.get();
        return rows.map(StudyMappers.card).toList();
      });

  @override
  Future<Result<void>> saveCards(List<StudyCard> cards) => _guard(() async {
    await _db.batch((b) {
      b.insertAllOnConflictUpdate(
        _db.studyCards,
        cards.map(StudyMappers.cardRow).toList(),
      );
    });
  });

  @override
  Future<Result<void>> saveReview(StudyCard card, AttemptLog log) =>
      _guard(() async {
        await _db.transaction(() async {
          await _db
              .into(_db.studyCards)
              .insertOnConflictUpdate(StudyMappers.cardRow(card));
          await _db.into(_db.reviewLogs).insert(StudyMappers.attemptRow(log));
        });
      });

  @override
  Future<Result<void>> logAttempt(AttemptLog log) => _guard(() async {
    await _db.into(_db.reviewLogs).insert(StudyMappers.attemptRow(log));
  });

  @override
  Future<Result<List<AttemptLog>>> attemptsSince(DateTime utc) =>
      _guard(() async {
        final rows =
            await (_db.select(_db.reviewLogs)
                  ..where((t) => t.reviewedAt.isBiggerOrEqualValue(utc.toUtc()))
                  ..orderBy([(t) => OrderingTerm.asc(t.reviewedAt)]))
                .get();
        return rows.map(StudyMappers.attempt).toList();
      });

  @override
  Future<Result<Map<DateTime, int>>> attemptsPerLocalDaySince(DateTime utc) =>
      _guard(() async {
        // Timestamps are ISO-8601 UTC text; 'localtime' converts with the
        // same system time zone Dart's toLocal() uses.
        final rows = await _db
            .customSelect(
              "SELECT date(reviewed_at, 'localtime') AS day, COUNT(*) AS n "
              'FROM review_logs WHERE reviewed_at >= ?1 GROUP BY day',
              variables: [Variable<DateTime>(utc.toUtc())],
              readsFrom: {_db.reviewLogs},
            )
            .get();
        return {
          for (final r in rows)
            _localMidnight(r.read<String>('day')): r.read<int>('n'),
        };
      });

  /// Studied days before today never change unless the data is replaced
  /// (import, reset), so they are computed once a day and kept; a load
  /// then only queries today. The cache is keyed by the day and by the row
  /// counts before today, which any replacement changes (PERF_LOG: Today
  /// redesign).
  ({DateTime day, int logs, int sessions, Map<DateTime, int> days})?
  _pastStudied;

  static const _studiedSql =
      'WITH a AS (SELECT date(reviewed_at, \'localtime\') AS day, '
      'COUNT(*) AS n FROM review_logs WHERE reviewed_at {cmp} ?1 '
      'GROUP BY day), '
      's AS (SELECT DISTINCT date(ended_at, \'localtime\') AS day '
      'FROM sessions WHERE ended_at IS NOT NULL AND ended_at {cmp} ?1 '
      "AND items_done >= 1 AND kind != 'soundlab') "
      'SELECT a.day AS day, a.n AS n FROM a '
      'WHERE a.n >= 10 OR a.day IN (SELECT day FROM s) '
      'UNION SELECT s.day AS day, 0 AS n FROM s '
      'WHERE s.day NOT IN (SELECT day FROM a)';

  Future<Map<DateTime, int>> _studiedWhere(
    String cmp,
    DateTime todayUtc,
  ) async {
    final rows = await _db
        .customSelect(
          _studiedSql.replaceAll('{cmp}', cmp),
          variables: [Variable<DateTime>(todayUtc)],
          readsFrom: {_db.reviewLogs, _db.sessions},
        )
        .get();
    return {
      for (final r in rows)
        _localMidnight(r.read<String>('day')): r.read<int>('n'),
    };
  }

  /// `xpFor` (progress/domain/services/streak.dart) written as SQL, built
  /// from it so the two cannot drift; an unknown verdict scores 0.
  static final _xp =
      'CASE evaluation ${[for (final v in Verdict.values) "WHEN '${v.name}' THEN ${xpFor(v, firstAttempt: true)}"].join(' ')} '
      'ELSE 0 END';

  @override
  Future<Result<int>> xpTotal() => _guard(() async {
    final row = await _db
        .customSelect(
          // Graded first attempts only (rating set): retries and
          // practice-only answers, such as a repeated topic session's
          // extras, earn nothing.
          'SELECT COALESCE(SUM($_xp), 0) AS xp FROM review_logs '
          'WHERE first_attempt = 1 AND rating IS NOT NULL',
          readsFrom: {_db.reviewLogs},
        )
        .getSingle();
    return row.read<int>('xp');
  });

  @override
  Future<Result<Map<DateTime, int>>> studiedDays(DateTime nowUtc) => _guard(
    () async {
      final today = localDay(nowUtc);
      final todayUtc = today.toUtc();
      final counts = await _db
          .customSelect(
            'SELECT (SELECT COUNT(*) FROM review_logs) - '
            '(SELECT COUNT(*) FROM review_logs WHERE reviewed_at >= ?1) '
            'AS logs, (SELECT COUNT(*) FROM sessions WHERE ended_at < ?1) '
            'AS sessions',
            variables: [Variable<DateTime>(todayUtc)],
            readsFrom: {_db.reviewLogs, _db.sessions},
          )
          .getSingle();
      final logs = counts.read<int>('logs');
      final sessions = counts.read<int>('sessions');
      final cached = _pastStudied;
      final Map<DateTime, int> past;
      if (cached != null &&
          cached.day == today &&
          cached.logs == logs &&
          cached.sessions == sessions) {
        past = cached.days;
      } else {
        past = await _studiedWhere('<', todayUtc);
        _pastStudied = (day: today, logs: logs, sessions: sessions, days: past);
      }
      return {...past, ...await _studiedWhere('>=', todayUtc)};
    },
  );

  @override
  Future<
    Result<
      ({
        int answers,
        int firstAttempts,
        int firstTryCorrect,
        int catchUpFirstAttempts,
        int minutes,
      })
    >
  >
  totalsSince(DateTime utc) => _guard(() async {
    final since = Variable<DateTime>(utc.toUtc());
    final logs = await _db
        .customSelect(
          'SELECT COUNT(*) AS answers, '
          'COALESCE(SUM(first_attempt), 0) AS firsts, '
          "COALESCE(SUM(first_attempt AND evaluation != 'wrong'), 0) AS ok, "
          'COALESCE(SUM(first_attempt AND session_id IN '
          "(SELECT id FROM sessions WHERE kind = 'catchup')), 0) AS cu "
          'FROM review_logs WHERE reviewed_at >= ?1',
          variables: [since],
          readsFrom: {_db.reviewLogs, _db.sessions},
        )
        .getSingle();
    final time = await _db
        .customSelect(
          'SELECT COALESCE(SUM((julianday(ended_at) - '
          'julianday(started_at)) * 86400), 0) AS secs FROM sessions '
          "WHERE ended_at >= ?1 AND kind != 'soundlab'",
          variables: [since],
          readsFrom: {_db.sessions},
        )
        .getSingle();
    return (
      answers: logs.read<int>('answers'),
      firstAttempts: logs.read<int>('firsts'),
      firstTryCorrect: logs.read<int>('ok'),
      catchUpFirstAttempts: logs.read<int>('cu'),
      minutes: (time.read<double>('secs') / 60).round(),
    );
  });

  @override
  Future<
    Result<
      ({
        int answers,
        int firstAttempts,
        int firstTryCorrect,
        int catchUpFirstAttempts,
        int minutes,
        int monthFirstAttempts,
        int monthWrong,
        int dueWeek,
        int dueTomorrow,
        DateTime? nextDue,
      })
    >
  >
  todayCounts({
    required DateTime nowUtc,
    required DateTime dayStartUtc,
    required DateTime monthAgoUtc,
    required DateTime weekEndUtc,
    required DateTime tomorrowEndUtc,
  }) => _guard(() async {
    // One round trip: drift runs queries one after another on its
    // background connection, so separate small queries add up (PERF_LOG).
    final r = await _db
        .customSelect(
          'SELECT '
          '(SELECT COUNT(*) FROM review_logs WHERE reviewed_at >= ?1) AS a, '
          '(SELECT COALESCE(SUM(first_attempt), 0) FROM review_logs '
          'WHERE reviewed_at >= ?1) AS f, '
          "(SELECT COALESCE(SUM(first_attempt AND evaluation != 'wrong'), 0) "
          'FROM review_logs WHERE reviewed_at >= ?1) AS ok, '
          '(SELECT COALESCE(SUM(first_attempt), 0) FROM review_logs '
          'WHERE reviewed_at >= ?1 AND session_id IN '
          "(SELECT id FROM sessions WHERE kind = 'catchup')) AS cu, "
          '(SELECT COALESCE(SUM((julianday(ended_at) - '
          'julianday(started_at)) * 86400), 0) FROM sessions '
          "WHERE ended_at >= ?1 AND kind != 'soundlab') AS secs, "
          '(SELECT COUNT(*) FROM review_logs WHERE first_attempt = 1 '
          'AND reviewed_at >= ?2) AS mf, '
          '(SELECT COUNT(*) FROM review_logs WHERE first_attempt = 1 '
          "AND evaluation = 'wrong' AND reviewed_at >= ?2) AS mw, "
          '(SELECT COUNT(*) FROM study_cards WHERE suspended = 0 '
          'AND due > ?3 AND due <= ?4) AS dw, '
          '(SELECT COUNT(*) FROM study_cards WHERE suspended = 0 '
          'AND due > ?3 AND due <= ?5) AS dt, '
          '(SELECT MIN(due) FROM study_cards WHERE suspended = 0 '
          'AND due > ?3) AS nd',
          variables: [
            Variable<DateTime>(dayStartUtc.toUtc()),
            Variable<DateTime>(monthAgoUtc.toUtc()),
            Variable<DateTime>(nowUtc.toUtc()),
            Variable<DateTime>(weekEndUtc.toUtc()),
            Variable<DateTime>(tomorrowEndUtc.toUtc()),
          ],
          readsFrom: {_db.reviewLogs, _db.sessions, _db.studyCards},
        )
        .getSingle();
    final next = r.readNullable<String>('nd');
    return (
      answers: r.read<int>('a'),
      firstAttempts: r.read<int>('f'),
      firstTryCorrect: r.read<int>('ok'),
      catchUpFirstAttempts: r.read<int>('cu'),
      minutes: (r.read<double>('secs') / 60).round(),
      monthFirstAttempts: r.read<int>('mf'),
      monthWrong: r.read<int>('mw'),
      dueWeek: r.read<int>('dw'),
      dueTomorrow: r.read<int>('dt'),
      nextDue: next == null ? null : DateTime.parse(next).toUtc(),
    );
  });

  @override
  Future<Result<List<({int seconds, int answers, int intros})>>> sessionPace(
    DateTime utc, {
    int limit = 10,
  }) => _guard(() async {
    final rows = await _db
        .customSelect(
          'SELECT CAST(ROUND((julianday(s.ended_at) - '
          'julianday(s.started_at)) * 86400) AS INTEGER) AS secs, '
          's.items_done AS answers, (SELECT COUNT(*) FROM item_intros i '
          'WHERE i.introduced_at >= s.started_at '
          'AND i.introduced_at <= s.ended_at) AS intros '
          'FROM sessions s WHERE s.ended_at IS NOT NULL '
          "AND s.started_at >= ?1 AND s.kind != 'soundlab' "
          'AND s.items_done >= 5 ORDER BY s.started_at DESC LIMIT ?2',
          variables: [Variable<DateTime>(utc.toUtc()), Variable<int>(limit)],
          readsFrom: {_db.sessions, _db.itemIntros},
        )
        .get();
    return [
      for (final r in rows)
        (
          seconds: r.read<int>('secs'),
          answers: r.read<int>('answers'),
          intros: r.read<int>('intros'),
        ),
    ];
  });

  @override
  Future<Result<({int total, int wrong})>> firstAttemptsSince(DateTime utc) =>
      _guard(() async {
        final r = await _db
            .customSelect(
              'SELECT COUNT(*) AS total, '
              "COALESCE(SUM(evaluation = 'wrong'), 0) AS wrong "
              'FROM review_logs WHERE first_attempt = 1 AND reviewed_at >= ?1',
              variables: [Variable<DateTime>(utc.toUtc())],
              readsFrom: {_db.reviewLogs},
            )
            .getSingle();
        return (total: r.read<int>('total'), wrong: r.read<int>('wrong'));
      });

  @override
  Future<Result<int>> dueCountBetween(DateTime fromUtc, DateTime toUtc) =>
      _guard(() async {
        final t = _db.studyCards;
        final n = t.id.count();
        final row =
            await (_db.selectOnly(t)
                  ..addColumns([n])
                  ..where(
                    t.suspended.equals(false) &
                        t.due.isBiggerThanValue(fromUtc.toUtc()) &
                        t.due.isSmallerOrEqualValue(toUtc.toUtc()),
                  ))
                .getSingle();
        return row.read(n) ?? 0;
      });

  @override
  Future<Result<DateTime?>> nextDueAfter(DateTime utc) => _guard(() async {
    final t = _db.studyCards;
    final first = t.due.min();
    final row =
        await (_db.selectOnly(t)
              ..addColumns([first])
              ..where(
                t.suspended.equals(false) &
                    t.due.isBiggerThanValue(utc.toUtc()),
              ))
            .getSingle();
    return row.read(first);
  });

  static DateTime _localMidnight(String isoDay) {
    final d = DateTime.parse(isoDay);
    return DateTime(d.year, d.month, d.day);
  }

  @override
  Future<Result<({int total, int correct})>> retentionSince(DateTime utc) =>
      _guard(() async {
        final t = _db.reviewLogs;
        final total = t.id.count();
        final correct = t.id.count(
          filter: t.rating.equals(Rating.again.index).not(),
        );
        final query = _db.selectOnly(t)
          ..addColumns([total, correct])
          ..where(
            t.reviewedAt.isBiggerOrEqualValue(utc.toUtc()) &
                t.firstAttempt.equals(true) &
                t.rating.isNotNull() &
                t.stateBefore.equals(CardState.review.index),
          );
        final row = await query.getSingle();
        return (total: row.read(total)!, correct: row.read(correct)!);
      });

  /// First attempts since ?1 with a plausible response time.
  static const _pace =
      'SELECT item_id, response_ms AS ms FROM review_logs '
      'WHERE reviewed_at >= ?1 AND first_attempt = 1 '
      'AND response_ms > 0 AND response_ms < 120000';

  @override
  Future<Result<int?>> medianResponseMsSince(DateTime utc) => _guard(() async {
    // The middle value (odd count) or the mean of the middle two.
    final row = await _db
        .customSelect(
          'WITH pace AS ($_pace), n AS (SELECT COUNT(*) AS c FROM pace) '
          'SELECT AVG(ms) AS median FROM (SELECT ms FROM pace ORDER BY ms '
          'LIMIT 2 - (SELECT c FROM n) % 2 '
          'OFFSET ((SELECT c FROM n) - 1) / 2)',
          variables: [Variable<DateTime>(utc.toUtc())],
          readsFrom: {_db.reviewLogs},
        )
        .getSingle();
    return row.read<double?>('median')?.round();
  });

  @override
  Future<Result<List<ItemPace>>> itemPaceSince(DateTime utc) =>
      _guard(() async {
        // Per item: rank the times; the median is the mean of ranks
        // (n + 1) / 2 and (n + 2) / 2 (the same rank when n is odd).
        final rows = await _db
            .customSelect(
              'SELECT item_id, AVG(ms) AS median, MAX(n) AS attempts FROM ('
              'SELECT item_id, ms, '
              'ROW_NUMBER() OVER (PARTITION BY item_id ORDER BY ms) AS rank, '
              'COUNT(*) OVER (PARTITION BY item_id) AS n FROM ($_pace)) '
              'WHERE rank IN ((n + 1) / 2, (n + 2) / 2) GROUP BY item_id',
              variables: [Variable<DateTime>(utc.toUtc())],
              readsFrom: {_db.reviewLogs},
            )
            .get();
        return [
          for (final r in rows)
            (
              itemId: r.read<String>('item_id'),
              medianMs: r.read<double>('median').round(),
              attempts: r.read<int>('attempts'),
            ),
        ];
      });

  @override
  Future<Result<List<AttemptLog>>> attemptsForItem(String itemId) =>
      _guard(() async {
        final rows =
            await (_db.select(_db.reviewLogs)
                  ..where((t) => t.itemId.equals(itemId))
                  ..orderBy([(t) => OrderingTerm.asc(t.reviewedAt)]))
                .get();
        return rows.map(StudyMappers.attempt).toList();
      });

  @override
  Future<Result<Set<String>>> introducedItemIds() => _guard(() async {
    final rows = await _db.select(_db.itemIntros).get();
    return rows.map((r) => r.itemId).toSet();
  });

  @override
  Future<Result<int>> introducedSince(DateTime utc) => _guard(() async {
    final count = _db.itemIntros.itemId.count();
    final query = _db.selectOnly(_db.itemIntros)
      ..addColumns([count])
      ..where(_db.itemIntros.introducedAt.isBiggerOrEqualValue(utc.toUtc()));
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  });

  @override
  Future<Result<void>> markIntroduced(String itemId, DateTime atUtc) =>
      _guard(() async {
        await _db
            .into(_db.itemIntros)
            .insert(
              ItemIntrosCompanion.insert(
                itemId: itemId,
                introducedAt: atUtc.toUtc(),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      });

  @override
  Future<Result<Set<String>>> openedGuideTopicIds() => _guard(() async {
    final rows = await (_db.select(
      _db.topicProgress,
    )..where((t) => t.guideOpenedAt.isNotNull())).get();
    return rows.map((r) => r.topicId).toSet();
  });

  @override
  Future<Result<void>> markGuideOpened(String topicId, DateTime atUtc) =>
      _guard(() async {
        final existing = await (_db.select(
          _db.topicProgress,
        )..where((t) => t.topicId.equals(topicId))).getSingleOrNull();
        if (existing?.guideOpenedAt != null) {
          return;
        }
        await _db
            .into(_db.topicProgress)
            .insertOnConflictUpdate(
              TopicProgressCompanion(
                topicId: Value(topicId),
                guideOpenedAt: Value(atUtc.toUtc()),
                introCompletedAt: Value(existing?.introCompletedAt),
              ),
            );
      });

  @override
  Future<Result<Map<String, String>>> mnemonics() => _guard(() async {
    final rows = await _db.select(_db.itemNotes).get();
    return {for (final r in rows) r.itemId: r.mnemonic};
  });

  @override
  Future<Result<void>> setMnemonic(
    String itemId,
    String text,
    DateTime atUtc,
  ) => _guard(() async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      await (_db.delete(
        _db.itemNotes,
      )..where((t) => t.itemId.equals(itemId))).go();
      return;
    }
    await _db
        .into(_db.itemNotes)
        .insertOnConflictUpdate(
          ItemNotesCompanion.insert(
            itemId: itemId,
            mnemonic: trimmed,
            updatedAt: atUtc.toUtc(),
          ),
        );
  });

  @override
  Future<Result<void>> setSuspended(String cardId, {required bool suspended}) =>
      _guard(() async {
        await (_db.update(_db.studyCards)..where((t) => t.id.equals(cardId)))
            .write(StudyCardsCompanion(suspended: Value(suspended)));
      });

  @override
  Future<Result<List<String>>> suspendOrphans(Set<String> validItemIds) =>
      _guard(() async {
        // Runs at every start: read the distinct item ids (hundreds), not
        // every card row (thousands after a year); usually nothing is
        // orphaned and there is no second query.
        final itemId = _db.studyCards.itemId;
        final query = _db.selectOnly(_db.studyCards, distinct: true)
          ..addColumns([itemId])
          ..where(_db.studyCards.suspended.equals(false));
        final missing = [
          for (final row in await query.get())
            if (!validItemIds.contains(row.read(itemId))) row.read(itemId)!,
        ];
        if (missing.isEmpty) {
          return const <String>[];
        }
        return _db.transaction(() async {
          final orphans =
              await (_db.select(_db.studyCards)..where(
                    (t) => t.suspended.equals(false) & t.itemId.isIn(missing),
                  ))
                  .map((r) => r.id)
                  .get();
          await (_db.update(_db.studyCards)..where((t) => t.id.isIn(orphans)))
              .write(const StudyCardsCompanion(suspended: Value(true)));
          return orphans;
        });
      });

  @override
  Future<Result<void>> startSession(StudySession session) => _guard(() async {
    await _db
        .into(_db.sessions)
        .insertOnConflictUpdate(
          SessionsCompanion.insert(
            id: session.id,
            startedAt: session.startedAt.toUtc(),
            kind: session.kind.name,
          ),
        );
  });

  @override
  Future<Result<void>> finishSession(
    String id, {
    required DateTime endedAt,
    required int itemsDone,
    required int correctFirstTry,
  }) => _guard(() async {
    await (_db.update(_db.sessions)..where((t) => t.id.equals(id))).write(
      SessionsCompanion(
        endedAt: Value(endedAt.toUtc()),
        itemsDone: Value(itemsDone),
        correctFirstTry: Value(correctFirstTry),
      ),
    );
  });

  @override
  Future<Result<List<StudySession>>> sessions() => _guard(() async {
    final rows = await (_db.select(
      _db.sessions,
    )..orderBy([(t) => OrderingTerm.asc(t.startedAt)])).get();
    return rows.map(StudyMappers.session).toList();
  });

  @override
  Future<Result<void>> logSpeechAttempt({
    required String itemId,
    required String transcript,
    required bool matched,
    required DateTime atUtc,
  }) => _guard(() async {
    await _db
        .into(_db.speechAttempts)
        .insert(
          SpeechAttemptsCompanion.insert(
            itemId: itemId,
            transcript: transcript,
            matched: matched,
            at: atUtc.toUtc(),
          ),
        );
  });

  @override
  Future<Result<({int attempts, int matched})>> speechStats() =>
      _guard(() async {
        final t = _db.speechAttempts;
        final attempts = t.id.count();
        final matched = t.id.count(filter: t.matched.equals(true));
        final row = await (_db.selectOnly(
          t,
        )..addColumns([attempts, matched])).getSingle();
        return (attempts: row.read(attempts)!, matched: row.read(matched)!);
      });

  @override
  Future<Result<void>> resetAll() => _guard(() async {
    await _db.transaction(() async {
      await _db.delete(_db.studyCards).go();
      await _db.delete(_db.reviewLogs).go();
      await _db.delete(_db.itemNotes).go();
      await _db.delete(_db.sessions).go();
      await _db.delete(_db.speechAttempts).go();
      await _db.delete(_db.topicProgress).go();
      await _db.delete(_db.itemIntros).go();
    });
  });
}
