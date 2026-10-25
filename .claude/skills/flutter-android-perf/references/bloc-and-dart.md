# BLoC, Dart and drift patterns for performance

Architecture rules come from `flutter-bloc`. This file only covers the cost
side: what makes a Bloc/Cubit, a repository or a query slow or racy, and the
simplest fix. Measure before applying anything that adds code.

## 1. Rebuild scoping

```dart
// One field drives one widget: select it.
final due = context.select((TodayCubit c) => switch (c.state) {
  TodayReady(:final dueCount) => dueCount,
  _ => 0,
});

// Or as a widget, when the value feeds a subtree:
BlocSelector<SettingsCubit, Settings, bool>(
  selector: (s) => s.autoPlay,
  builder: (context, autoPlay) => Switch(value: autoPlay, onChanged: …),
);

// Coarse filter on a builder:
BlocBuilder<SessionBloc, SessionState>(
  buildWhen: (a, b) => a.runtimeType != b.runtimeType || a.progress != b.progress,
  builder: …,
);

// Side effects never live in builder; use a listener with listenWhen.
BlocListener<SettingsCubit, Settings>(
  listenWhen: (a, b) => a.voice != b.voice,
  listener: (context, s) => …,
);
```

Rule of thumb: a `BlocBuilder` over a whole page is fine when every state
change changes most of the page (a session moving to the next exercise). It
is wasteful when a timer, a text field or a toggle emits often and only one
line changes.

## 2. Emitting

- Emit only when something changed. `Equatable` makes `emit` skip identical
  states, but equality over big lists is O(n) per emit. For large
  collections, keep them in state as unmodifiable lists created once, and
  compare by identity (a `revision` int in props, or `identical` checks in
  `buildWhen`).
- Check `isClosed` after every `await` before `emit` in a Cubit (a closed
  cubit throws on emit). Bloc handlers get this for free through the
  `Emitter`, which becomes inactive when the bloc closes or the handler is
  cancelled.
- Compute derived data (sorted, grouped, formatted) in the cubit once, not in
  `build()`.

## 3. Concurrency: transformers are per handler

```dart
// Looks safe, is not: each handler has its own queue, so a
// FeedbackContinued can run while AnswerSubmitted is still awaiting I/O.
on<AnswerSubmitted>(_onAnswer, transformer: sequential());
on<FeedbackContinued>(_onContinue, transformer: sequential());

// Bloc-wide ordering: one handler on the sealed base type.
on<SessionEvent>(
  (event, emit) => switch (event) {
    AnswerSubmitted() => _onAnswer(event, emit),
    FeedbackContinued() => _onContinue(event, emit),
    // … exhaustive …
  },
  transformer: sequential(),
);
```

Keep genuinely independent, side-effect-only events (e.g. logging a speech
attempt that touches no shared fields) out of the sequential queue if they
must not wait behind slow handlers. Otherwise put them in.

Test it: a `bloc_test` that adds two different event types back-to-back while
the first handler is suspended on a `Completer` in a fake repository, then
asserts the state sequence is the serial one.

Other transformers: `droppable()` for "ignore taps while busy" (a submit
button), `restartable()` for search/typeahead (only the latest query
matters).

## 4. Parallel independent I/O

```dart
// Serial: total = sum of latencies.
final a = await repo.dueCards(now);
final b = await repo.introducedItemIds();

// Parallel: total = max of latencies (Dart 3 records of futures).
final (a, b) = await (repo.dueCards(now), repo.introducedItemIds()).wait;
```

With a single SQLite connection the queries still execute one after another
on the drift isolate, but the round trips and the main-isolate gaps between
them overlap. Measure; it is usually a small, free win.

## 5. Isolates

- `Isolate.run(() => parse(raw))` for one-off heavy work: decoding large
  JSON, building indexes, statistics over thousands of rows. The closure must
  capture only sendable data (no `BuildContext`, no open DB handles, no
  plugins). Return immutable, plain objects.
- The result is transferred without copying (`Isolate.exit`), but the
  **arguments are copied**. Send the raw `String`, not a big object graph.
- `rootBundle.loadString` goes through the platform asset channel. Load the
  strings on the main isolate (cheap), then parse them in the isolate. Using
  the bundle inside a background isolate needs
  `BackgroundIsolateBinaryMessenger.ensureInitialized`, which is more moving
  parts for no gain here.
- Don't isolate work that takes < ~4 ms; spawn cost can exceed the gain.

## 6. drift

```dart
// Count in SQL, not in Dart.
final n = db.speechAttempts.id.count();
final hits = db.speechAttempts.id.count(filter: db.speechAttempts.matched);
final row = await (db.selectOnly(db.speechAttempts)..addColumns([n, hits]))
    .getSingle();

// Aggregate per day in SQL (text timestamps: substr to the date part,
// or store/compute a day key); read only what the chart needs.

// Index every WHERE/ORDER BY column on growing tables:
@TableIndex(name: 'idx_logs_item', columns: {#itemId})
```

- Adding an index is a schema change: bump `schemaVersion`, add
  `m.createIndex(...)` in `onUpgrade`, and add a migration test (drift
  `schema dump` + `SchemaVerifier`).
- Streams (`watch()`) re-run the query on every write to the table. Don't
  `watch()` a whole growing table from a widget; watch an aggregate.
- `batch()` for many inserts; `transaction()` for read-modify-write
  consistency.
- Row mapping (`StudyMappers.card(row)`) for 10,000 rows is measurable on
  the UI isolate. Avoid loading 10,000 rows when the screen shows 20 numbers.

## 7. Change fan-out

A global "data changed" broadcast that every alive cubit listens to makes all
of them reload at the same moment (typically right after a session ends, when
the user is looking at a summary animation). Options, simplest first:

1. Mark cubits stale on the signal; reload in the tab's
   visibility callback (e.g. when `StatefulShellRoute` switches to that
   branch) instead of immediately.
2. Coalesce: one reload per N ms however many signals arrive.
3. Deltas: the session tells listeners which items changed; cubits patch
   their state instead of reloading everything.

## 8. Time

- Durations (response time, timeouts): `Stopwatch`, which is monotonic.
  `DateTime.now()` differences break when the wall clock jumps.
- Timestamps that are stored: the injected `Clock`, in UTC.

## 9. Test harness hygiene that affects measurement

- Close every `AppDatabase` a test opens (`addTearDown(db.close)`). drift
  warns "created the database class multiple times" when a previous instance
  is still open; leaked executors make timing tests noisy.
- Benchmarks get their own tag so the regular suite stays fast.
