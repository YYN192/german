import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/core/events/progress_changes.dart';
import 'package:stufe/core/random/rng.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/entities/session_entry.dart';
import 'package:stufe/features/practice/domain/generators/exercise_factory.dart';
import 'package:stufe/features/practice/domain/generators/gen_context.dart';
import 'package:stufe/features/practice/domain/usecases/session_usecases.dart';
import 'package:stufe/features/progress/domain/services/streak.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/srs/domain/usecases/srs_usecases.dart';

part 'session_event.dart';
part 'session_state.dart';

/// The most one pause between two session events adds to the session time:
/// a phone left overnight is not study (docs/DECISIONS.md).
const _idleCap = Duration(minutes: 2);

/// Runs one study session (§3.3). Event-driven because the order matters:
/// submit → feedback → continue → next. Answers are processed
/// sequentially, so a double tap on Check cannot grade twice (§6.3).
class SessionBloc extends Bloc<SessionEvent, SessionState> {
  SessionBloc({
    required this._curriculum,
    required this._settings,
    required BuildSession buildSession,
    required this._introduce,
    required this._submit,
    required this._commit,
    required this._finish,
    required this._previews,
    required this._factory,
    required this._repo,
    required this._clock,
    required this._newId,
    Rng? rng,
    this._changes,
  }) : _build = buildSession,
       _rng = rng ?? Rng(),
       super(const SessionLoading()) {
    // One queue for every event type: transformers are per handler, and all
    // handlers share the queue, the pending answer and the counters. With a
    // handler per type, Finish could run while Continue was still saving
    // the same answer and save it twice (W1, docs/DECISIONS.md).
    on<SessionEvent>((event, emit) {
      _countTime();
      return switch (event) {
        SessionStarted() => _onStarted(event, emit),
        IntroContinued() => _onIntroContinued(event, emit),
        AnswerSubmitted() => _onAnswer(event, emit),
        AnswerOverridden() => _onOverride(event, emit),
        FeedbackContinued() => _onContinue(event, emit),
        LeechResolved() => _onLeechResolved(event, emit),
        SpeechAttemptLogged() => _onSpeech(event, emit),
        SessionFinishRequested() => _onFinish(event, emit),
      };
    }, transformer: sequential());
  }

  final CurriculumStore _curriculum;
  final Settings Function() _settings;
  final BuildSession _build;
  final IntroduceItems _introduce;
  final SubmitAnswer _submit;
  final CommitAttempt _commit;
  final FinishSession _finish;
  final PreviewIntervals _previews;
  final ExerciseFactory _factory;
  final StudyRepository _repo;
  final Clock _clock;
  final String Function() _newId;
  final Rng _rng;
  final ProgressChanges? _changes;

  // Session-local state that widgets never need.
  final List<SessionEntry> _queue = [];
  final Map<String, List<StudyCard>> _introducedCards = {};
  final Map<String, StudyCard> _latestCards = {};
  final Map<String, String> _mnemonics = {};
  final List<String> _newLearned = [];
  final Map<String, String> _toWatch = {};
  late GenContext _ctx;
  late DateTime _lastEventAt;
  Duration _studyTime = Duration.zero;
  String _sessionId = '';
  SessionKind _kind = SessionKind.general;
  String? _topicId;
  int _done = 0;
  int _firstAttempts = 0;
  final _sprintMs = <int>[];
  int _correctFirstTry = 0;
  int _xp = 0;

  /// Studied days as the session began, read in the background, so the
  /// summary can tell what this session achieved (milestones).
  Future<Result<Map<DateTime, int>>>? _studiedBefore;
  int _entryKey = 0;
  bool _graded = true;
  bool _finished = false;

  Curriculum get _c => _curriculum.current;

  /// Adds the pause since the previous event, up to [_idleCap]. A device
  /// clock set back adds nothing.
  void _countTime() {
    if (_sessionId.isEmpty) {
      return;
    }
    final now = _clock.nowUtc();
    final gap = now.difference(_lastEventAt);
    if (!gap.isNegative) {
      _studyTime += gap < _idleCap ? gap : _idleCap;
    }
    _lastEventAt = now;
  }

  Future<void> _onStarted(
    SessionStarted event,
    Emitter<SessionState> emit,
  ) async {
    emit(const SessionLoading());
    _kind = event.kind;
    _topicId = event.topicId;
    _sessionId = _newId();
    _lastEventAt = _clock.nowUtc();
    _studyTime = Duration.zero;
    _studiedBefore = _repo.studiedDays(_lastEventAt);
    final r = await _build(
      curriculum: _c,
      settings: _settings(),
      kind: event.kind,
      rng: _rng,
      sessionId: _sessionId,
      topicId: event.topicId,
      limit: event.limit ?? (event.kind == SessionKind.quick ? 38 : null),
      itemIds: event.itemIds,
    );
    switch (r) {
      case Err(:final failure):
        emit(SessionFailed(failure.message));
      case Ok(:final value):
        _mnemonics.addAll(value.context.mnemonics);
        _ctx = GenContext(
          curriculum: _c,
          rng: _rng,
          settings: _settings(),
          seenItemIds: {...value.context.seenItemIds},
          mnemonics: _mnemonics,
          hour: value.context.hour,
        );
        _queue.addAll(value.queue);
        if (_queue.isEmpty) {
          await _complete(
            emit,
            emptyReason: value.newCapReached
                ? 'You’re all caught up, and today’s new items are done.'
                : 'You’re all caught up. Nothing is due right now.',
          );
          return;
        }
        await _showNext(
          emit,
          notice: value.newCapReached
              ? 'Today’s new items are done; this session is reviews only.'
              : null,
        );
    }
  }

  Future<void> _showNext(Emitter<SessionState> emit, {String? notice}) async {
    while (_queue.isNotEmpty) {
      final entry = _queue.first;
      _entryKey++;
      switch (entry) {
        case IntroEntry(:final itemId):
          final item = _c.item(itemId);
          if (item == null) {
            _queue.removeAt(0);
            continue;
          }
          emit(
            _running(
              intro: item,
              introMnemonic: _mnemonics[itemId],
            ).copyWith(notice: () => notice),
          );
          return;
        case FirstRetrievalEntry(:final itemId):
          final cards = _introducedCards[itemId] ?? const [];
          final item = _c.item(itemId);
          if (cards.isEmpty || item == null) {
            _queue.removeAt(0);
            continue;
          }
          _graded = true;
          final card = _latest(cards.first);
          _emitExercise(emit, _factory.forCard(card, item, _ctx), notice);
          return;
        case CardEntry(:final card, :final plan, :final graded):
          final item = _c.item(card.itemId);
          if (item == null) {
            _queue.removeAt(0);
            continue;
          }
          _graded = graded;
          final latest = _latest(card);
          final exercise = plan == null
              ? _factory.forCard(latest, item, _ctx)
              : (_factory.build(plan, latest, item, _ctx) ??
                    _factory.forCard(latest, item, _ctx));
          _emitExercise(emit, exercise, notice);
          return;
        case PracticeEntry(:final exercise):
          _graded = false;
          _emitExercise(emit, exercise, notice);
          return;
        case RetryEntry(:final exercise, :final card):
          final item = _c.item(exercise.itemId);
          final fresh = card != null && item != null
              ? _factory.forCard(_latest(card), item, _ctx)
              : exercise;
          _emitExercise(emit, fresh, notice, isRetry: true);
          return;
      }
    }
    await _complete(emit);
  }

  StudyCard _latest(StudyCard card) => _latestCards[card.id] ?? card;

  void _emitExercise(
    Emitter<SessionState> emit,
    Exercise exercise,
    String? notice, {
    bool isRetry = false,
  }) {
    final withNote = exercise.withFeedback(
      exercise.feedback.withMnemonic(_mnemonics[exercise.itemId]),
    );
    final card = withNote.card;
    emit(
      _running(
        exercise: withNote,
        isRetry: isRetry,
        previews: withNote is FlashcardExercise && card != null && !isRetry
            ? _previews(card)
            : const {},
      ).copyWith(notice: () => notice),
    );
  }

  SessionRunning _running({
    ContentItem? intro,
    String? introMnemonic,
    Exercise? exercise,
    bool isRetry = false,
    SessionPhase phase = SessionPhase.answering,
    PendingAttempt? pending,
    Map<Rating, String> previews = const {},
    LeechPrompt? leech,
  }) => SessionRunning(
    sessionId: _sessionId,
    kind: _kind,
    topicId: _topicId,
    done: _done,
    remaining: _queue.length,
    intro: intro,
    introMnemonic: introMnemonic,
    exercise: exercise,
    isRetry: isRetry,
    phase: phase,
    pending: pending,
    previews: previews,
    leech: leech,
    entryKey: _entryKey,
    xp: _xp,
  );

  Future<void> _onIntroContinued(
    IntroContinued event,
    Emitter<SessionState> emit,
  ) async {
    final s = state;
    if (s is! SessionRunning || s.intro == null) {
      return;
    }
    final item = s.intro!;
    final note = event.mnemonic?.trim() ?? '';
    if (note.isNotEmpty) {
      _mnemonics[item.id] = note;
      await _repo.setMnemonic(item.id, note, _clock.nowUtc());
    }
    final r = await _introduce(_c, [item], activeTopicId: _topicId);
    if (r case Ok(:final value)) {
      _introducedCards[item.id] = value;
      _ctx.seenItemIds.add(item.id);
      // Extra facets unlocked at once (e.g. gender in a gender topic) are
      // practised later in this session, away from their sibling.
      for (final extra in value.skip(1)) {
        _queue.add(CardEntry(extra));
      }
    }
    _newLearned.add(item.display);
    _queue.removeAt(0);
    await _showNext(emit);
  }

  Future<void> _onAnswer(
    AnswerSubmitted event,
    Emitter<SessionState> emit,
  ) async {
    final s = state;
    if (s is! SessionRunning ||
        s.exercise == null ||
        s.phase != SessionPhase.answering) {
      return;
    }
    final pending = _submit(
      exercise: s.exercise!,
      answer: event.answer,
      settings: _settings(),
      responseMs: event.responseMs,
      firstAttempt: !s.isRetry,
      graded: _graded,
    );
    if (s.exercise is FlashcardExercise) {
      // Self-graded: the rating buttons are the feedback (§3.3).
      await _commitAndAdvance(emit, s, pending);
      return;
    }
    emit(s.copyWith(phase: SessionPhase.feedback, pending: () => pending));
  }

  Future<void> _onOverride(
    AnswerOverridden event,
    Emitter<SessionState> emit,
  ) async {
    final s = state;
    if (s is! SessionRunning || !s.canOverride) {
      return;
    }
    emit(s.copyWith(pending: () => s.pending!.override()));
  }

  Future<void> _onContinue(
    FeedbackContinued event,
    Emitter<SessionState> emit,
  ) async {
    final s = state;
    if (s is! SessionRunning ||
        s.phase != SessionPhase.feedback ||
        s.pending == null ||
        s.leech != null) {
      return;
    }
    await _commitAndAdvance(emit, s, s.pending!);
  }

  Future<void> _commitAndAdvance(
    Emitter<SessionState> emit,
    SessionRunning s,
    PendingAttempt pending,
  ) async {
    final r = await _commit(pending, sessionId: _sessionId);
    ReviewOutcome? outcome;
    switch (r) {
      case Err(:final failure):
        emit(SessionFailed(failure.message));
        return;
      case Ok(:final value):
        outcome = value;
    }
    if (outcome != null) {
      _latestCards[outcome.card.id] = outcome.card;
    }
    _record(pending);
    _queue.removeAt(0);
    if (pending.isWrong) {
      final card = pending.exercise.card;
      final at = _rng.between(3, 5);
      final entry = RetryEntry(
        pending.exercise,
        card: card == null ? null : _latest(card),
      );
      _queue.insert(at < _queue.length ? at : _queue.length, entry);
    }
    if (outcome != null && outcome.becameLeech) {
      emit(
        _running(
          leech: _leechPrompt(outcome.card, pending.exercise),
          exercise: pending.exercise,
          phase: SessionPhase.feedback,
          pending: pending,
        ),
      );
      return;
    }
    await _showNext(emit);
  }

  void _record(PendingAttempt p) {
    _done++;
    // Same rule as StudyRepository.xpTotal: graded first attempts only.
    if (p.graded) {
      _xp += xpFor(p.verdict, firstAttempt: p.firstAttempt);
    }
    if (!p.firstAttempt) {
      return;
    }
    _firstAttempts++;
    if (p.exercise case ArticleExercise(sprint: true)) {
      _sprintMs.add(p.responseMs);
    }
    if (p.overridden || p.evaluation is! Wrong) {
      _correctFirstTry++;
    } else {
      final item = _c.item(p.exercise.itemId);
      if (item != null) {
        _toWatch[item.id] = item.display;
      }
    }
  }

  LeechPrompt _leechPrompt(StudyCard card, Exercise exercise) {
    final item = _c.item(card.itemId);
    String? pair;
    if (item is SoundRule) {
      final p = _c.itemsOfType<MinimalPair>().where(
        (m) => m.soundRuleId == item.id,
      );
      if (p.isNotEmpty) {
        pair = p.first.display;
      }
    }
    return LeechPrompt(
      itemId: card.itemId,
      cardId: card.id,
      display: item?.display ?? card.itemId,
      ruleText: exercise.feedback.ruleText,
      relatedPair: pair,
      mnemonic: _mnemonics[card.itemId],
    );
  }

  Future<void> _onLeechResolved(
    LeechResolved event,
    Emitter<SessionState> emit,
  ) async {
    final s = state;
    if (s is! SessionRunning || s.leech == null) {
      return;
    }
    final leech = s.leech!;
    final now = _clock.nowUtc();
    final note = event.mnemonic?.trim() ?? '';
    if (note.isNotEmpty) {
      _mnemonics[leech.itemId] = note;
      await _repo.setMnemonic(leech.itemId, note, now);
    }
    final card = _latestCards[leech.cardId];
    if (card != null) {
      final updated = card.copyWith(
        leechPromptedAt: now,
        suspended: event.suspend ? true : null,
      );
      _latestCards[card.id] = updated;
      await _repo.saveCards([updated]);
      if (event.suspend) {
        _queue.removeWhere(
          (e) =>
              (e is RetryEntry && e.card?.id == card.id) ||
              (e is CardEntry && e.card.id == card.id),
        );
      }
    }
    await _showNext(emit);
  }

  Future<void> _onSpeech(
    SpeechAttemptLogged event,
    Emitter<SessionState> emit,
  ) async {
    await _repo.logSpeechAttempt(
      itemId: event.itemId,
      transcript: event.transcript,
      matched: event.matched,
      atUtc: _clock.nowUtc(),
    );
  }

  Future<void> _onFinish(
    SessionFinishRequested event,
    Emitter<SessionState> emit,
  ) async {
    final s = state;
    if (s is SessionRunning &&
        s.phase == SessionPhase.feedback &&
        s.pending != null) {
      // Progress already graded is kept (§4.5 step 6).
      final r = await _commit(s.pending!, sessionId: _sessionId);
      if (r is Ok) {
        _record(s.pending!);
      }
    }
    await _complete(emit);
  }

  Future<void> _complete(
    Emitter<SessionState> emit, {
    String? emptyReason,
  }) async {
    if (!_finished && _sessionId.isNotEmpty) {
      _finished = true;
      await _finish(
        _sessionId,
        itemsDone: _done,
        correctFirstTry: _correctFirstTry,
      );
      _changes?.notify();
    }
    // The streak and milestones this session reached; a failed read only
    // hides them.
    final now = _clock.nowUtc();
    // Before and after are both judged on the day the session ends, the
    // day it counts for (studiedDays), so one that crosses midnight still
    // compares like with like.
    final today = localDay(now);
    final (beforeR, afterR, xpR) = await (
      _studiedBefore ?? _repo.studiedDays(now),
      _repo.studiedDays(now),
      _repo.xpTotal(),
    ).wait;
    if (isClosed) {
      return;
    }
    StreakInfo? streakOf(Result<Map<DateTime, int>> r) => switch (r) {
      Ok(:final value) => streak(today: today, studiedDays: value.keys),
      Err() => null,
    };
    final after = _done > 0 ? streakOf(afterR) : null;
    final before = streakOf(beforeR);
    final xpTotal = switch (xpR) {
      Ok(:final value) => value,
      Err() => null,
    };
    final reached = after == null || before == null || xpTotal == null
        ? const <Milestone>[]
        : milestones(
            before: before,
            after: after,
            xpBefore: xpTotal - _xp,
            xpAfter: xpTotal,
          );
    emit(
      SessionDone(
        SessionSummary(
          itemsDone: _done,
          firstAttempts: _firstAttempts,
          correctFirstTry: _correctFirstTry,
          elapsed: _studyTime,
          newLearned: List.unmodifiable(_newLearned),
          toWatch: [
            for (final MapEntry(:key, :value) in _toWatch.entries)
              (id: key, display: value),
          ],
          sprintMedianMs: _median(_sprintMs),
          xpEarned: _xp,
          streakDays: after?.current,
          milestones: reached,
        ),
        emptyReason: emptyReason,
      ),
    );
  }

  static int? _median(List<int> values) {
    if (values.isEmpty) {
      return null;
    }
    final v = [...values]..sort();
    final mid = v.length ~/ 2;
    return v.length.isOdd ? v[mid] : ((v[mid - 1] + v[mid]) / 2).round();
  }
}
