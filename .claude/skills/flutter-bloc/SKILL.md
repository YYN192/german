---
name: flutter-bloc
description: >-
  Architecture and layout standard for ALL Flutter/Dart work in this project.
  Use whenever writing, refactoring, or reviewing Flutter code — new screens,
  widgets, state management, features, repositories, or responsive layouts, and
  any task mentioning Flutter, Dart, BLoC, Cubit, widget, or a `.dart` file.
  Enforces clean layered architecture (domain/data/presentation), BLoC/Cubit for
  presentation logic, and adaptive layouts instead of fixed-pixel Material
  defaults. Pair with `flutter-distinctive-design` for visual styling.
---

# Flutter + BLoC Clean Architecture

Default standard for Flutter code in this project. When asked to "build a settings
screen" (or any feature), produce: clean layer separation, a Bloc/Cubit for
presentation logic, and a responsive layout — without being re-asked.

## The one rule everything else follows

**Source dependencies point inward.** `presentation → domain ← data`. The domain
layer is pure Dart and imports **no** Flutter, no bloc, no JSON/HTTP. Everything
else is a consequence of this. If an entity imports `package:flutter/*` or
`package:bloc/*`, the architecture is already broken.

## Layers

| Layer | Contains | May import | Never imports |
|---|---|---|---|
| **domain** | entities, repository **interfaces** (abstract), use-cases (optional) | pure Dart only | Flutter, bloc, http, DTOs |
| **data** | repository **implementations**, data sources (remote/local), models/DTOs + mappers | domain, http/db/json | flutter widgets, bloc |
| **presentation** | widgets, Bloc/Cubit, states, events | domain, flutter, bloc | data sources, DTOs |

- **Repositories** are the single source of truth. The interface lives in `domain`;
  the implementation lives in `data`. Data sources return **DTOs**; the repo maps
  DTO → **entity**. Only entities cross into domain/presentation.
- **Bloc/Cubit is the view-model of the presentation layer.** It consumes
  use-cases (or repository *interfaces* directly in simple apps) — **never** data
  sources. It holds no business rules that belong in the domain.
- **Use-cases are optional.** Add one only when it earns its place: merging
  multiple repositories, genuinely complex logic, or logic reused across blocs.
  Don't wrap a one-line repo call in a use-case class.

## Folder structure — feature-first

Organize by **feature = a user task** (auth, settings, cart), *not* by screen and
*not* layer-first. Deleting a feature = deleting one folder.

```
lib/
├── features/
│   └── settings/
│       ├── domain/
│       │   ├── entities/settings.dart
│       │   └── repositories/settings_repository.dart      # abstract interface
│       ├── data/
│       │   ├── models/settings_model.dart                 # DTO + fromJson/toEntity
│       │   ├── datasources/settings_local_data_source.dart
│       │   └── repositories/settings_repository_impl.dart # implements domain iface
│       └── presentation/
│           ├── bloc/settings_bloc.dart
│           ├── bloc/settings_event.dart
│           ├── bloc/settings_state.dart
│           └── view/settings_page.dart
├── core/            # shared: Result/Failure, theme, extensions, error types
├── common_widgets/  # genuinely shared widgets
└── routing/
```

Naming: files `snake_case.dart`; classes `PascalCase`; one public bloc/state/event
set per feature. `SettingsBloc`, `SettingsState`, `SettingsEvent`.

## State: sealed classes + a Result type

Model states as a **`sealed`** hierarchy so the compiler forces the UI to handle
every case with an exhaustive `switch`. Model failures with a dependency-free
sealed `Result` at repository boundaries (prefer this over throwing across layers;
use `fpdart`'s `Either` only if the team already uses FP).

```dart
// core/result.dart — no external dependency, exhaustively matchable
sealed class Result<T> {
  const Result();
}
class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}
class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}

sealed class Failure {
  const Failure(this.message);
  final String message;
}
class NetworkFailure extends Failure { const NetworkFailure([super.message = 'Network error']); }
class CacheFailure extends Failure { const CacheFailure([super.message = 'Cache error']); }
```

## BLoC API you will actually use (verified against the `bloc` package)

- `Cubit<State>`: methods call `emit(newState)`; read via `state`. Use for simple
  direct changes.
- `Bloc<Event, State>`: UI calls `add(event)`; register handlers
  `on<MyEvent>((event, emit) { ... emit(newState); });`. Use when you want an event
  log or event-concurrency control.
- **States must be immutable** and value-comparable (`Equatable` or `freezed`) —
  identical consecutive states are dropped and won't rebuild. Never mutate a state
  object; build a new one with `copyWith`.
- **Do not** use `mapEventToState` — it's removed. Use `on<Event>` handlers.
- Event concurrency via `bloc_concurrency` transformers, passed as `transformer:`:
  `concurrent()` (default), `sequential()`, `droppable()` (dedupe submit spam),
  `restartable()` (search-as-you-type — cancels stale work).
- Widgets: `BlocProvider`/`MultiBlocProvider` (DI, auto-closes what it creates),
  `BlocBuilder`(`buildWhen`), `BlocListener`(`listenWhen`, side effects only),
  `BlocConsumer`, `BlocSelector` (rebuild on a slice). In callbacks use
  `context.read<B>()`; to subscribe use `context.watch`/`context.select`.
- Side effects (navigation, snackbars, dialogs) go in `BlocListener`, **never** in
  `build()` (build must be side-effect-free and may run every frame).

## Rules for writing new Flutter code here

1. UI widgets **never** call repositories or data sources directly. UI → Bloc →
   use-case/repository interface.
2. **One bloc per feature**, not per screen. No god blocs.
3. Domain layer is pure Dart — no `package:flutter`, no `package:bloc`, no JSON.
4. Repositories return **entities** (or `Result<Entity>`), never DTOs/`Map`s.
5. Emit **new immutable** states; use `sealed` state hierarchies + exhaustive
   `switch` in `build`.
6. Scope rebuilds: wrap only state-dependent widgets in `BlocBuilder`/`BlocSelector`;
   mark static subtrees `const`.
7. Business logic never lives in `build()`.
8. Heavy CPU work (large JSON parse, image processing) goes behind `compute()` /
   `Isolate.run` in the data layer — `async`/`await` alone does NOT parallelize.

---

## Before / after examples

### Example 1 — business logic in a widget → clean layers + Cubit

**Before (anti-pattern): fetching, parsing, and error handling inside `build`.**

```dart
class ProfilePage extends StatefulWidget {
  @override State<ProfilePage> createState() => _ProfilePageState();
}
class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? user;
  bool loading = true;
  @override void initState() {
    super.initState();
    http.get(Uri.parse('https://api.example.com/me')).then((r) {   // ❌ HTTP in the widget
      setState(() { user = jsonDecode(r.body); loading = false; }); // ❌ DTO leaks into UI
    });
  }
  @override Widget build(BuildContext context) {
    if (loading) return const CircularProgressIndicator();
    return Text(user!['display_name']);                            // ❌ raw map keys in UI
  }
}
```

**After — domain / data / presentation.**

```dart
// domain/entities/user.dart  (pure Dart)
class User {
  const User({required this.id, required this.displayName});
  final String id;
  final String displayName;
}

// domain/repositories/user_repository.dart  (interface owned by domain)
abstract interface class UserRepository {
  Future<Result<User>> getCurrentUser();
}

// data/models/user_model.dart  (DTO stays in data)
class UserModel {
  UserModel({required this.id, required this.displayName});
  factory UserModel.fromJson(Map<String, dynamic> j) =>
      UserModel(id: j['id'] as String, displayName: j['display_name'] as String);
  final String id;
  final String displayName;
  User toEntity() => User(id: id, displayName: displayName);
}

// data/repositories/user_repository_impl.dart
class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl(this._remote);
  final UserRemoteDataSource _remote;
  @override
  Future<Result<User>> getCurrentUser() async {
    try {
      final dto = await _remote.fetchCurrentUser();   // returns UserModel
      return Ok(dto.toEntity());
    } on SocketException {
      return const Err(NetworkFailure());
    }
  }
}

// presentation/bloc/profile_cubit.dart
sealed class ProfileState { const ProfileState(); }
class ProfileLoading extends ProfileState { const ProfileLoading(); }
class ProfileLoaded  extends ProfileState { const ProfileLoaded(this.user); final User user; }
class ProfileError   extends ProfileState { const ProfileError(this.message); final String message; }

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repo) : super(const ProfileLoading());
  final UserRepository _repo;                          // depends on the INTERFACE
  Future<void> load() async {
    emit(const ProfileLoading());
    final result = await _repo.getCurrentUser();
    switch (result) {
      case Ok(:final value):   emit(ProfileLoaded(value));
      case Err(:final failure): emit(ProfileError(failure.message));
    }
  }
}

// presentation/view/profile_page.dart
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => ProfileCubit(c.read<UserRepository>())..load(),
      child: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) => switch (state) {   // exhaustive — compiler-checked
          ProfileLoading()      => const Center(child: CircularProgressIndicator()),
          ProfileLoaded(:final user) => Text(user.displayName),
          ProfileError(:final message) => Text(message),
        },
      ),
    );
  }
}
```

### Example 2 — event-driven Bloc with concurrency control (search)

Business logic in a widget's `onChanged` → a Bloc with `restartable()` so stale
searches are cancelled.

```dart
// events
sealed class SearchEvent { const SearchEvent(); }
class QueryChanged extends SearchEvent { const QueryChanged(this.q); final String q; }

// state (Equatable for value equality → no rebuild on identical state)
class SearchState extends Equatable {
  const SearchState({this.results = const [], this.loading = false});
  final List<Product> results;
  final bool loading;
  SearchState copyWith({List<Product>? results, bool? loading}) =>
      SearchState(results: results ?? this.results, loading: loading ?? this.loading);
  @override List<Object?> get props => [results, loading];
}

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._searchProducts) : super(const SearchState()) {
    on<QueryChanged>(
      (event, emit) async {
        emit(state.copyWith(loading: true));
        final result = await _searchProducts(event.q);   // a use-case
        switch (result) {
          case Ok(:final value): emit(SearchState(results: value, loading: false));
          case Err():            emit(state.copyWith(loading: false));
        }
      },
      transformer: restartable(),                          // cancel stale queries
    );
  }
  final SearchProducts _searchProducts;
}

// in the widget: TextField(onChanged: (q) => context.read<SearchBloc>().add(QueryChanged(q)))
```

---

## Responsive layout (part of this standard)

Fixed-pixel layouts are an anti-pattern. Build layouts that adapt phone → tablet →
desktop. Understand Flutter's constraint model: **constraints go down, sizes go up,
parent sets position** — a widget can't exceed the constraints its parent gives it.

**Core tools**
- `Row` / `Column` / `Flex` — linear layout. Set `mainAxisAlignment` /
  `crossAxisAlignment`; don't hardcode gaps with magic `SizedBox` everywhere.
- `Expanded` / `Flexible` — divide free space along the main axis by `flex`.
  `Expanded` fills; `Flexible` allows-but-doesn't-force. Use these instead of fixed
  widths so children scale with the viewport.
- `LayoutBuilder` — get the **parent's** constraints (`constraints.maxWidth`) to
  switch layouts locally. Prefer this to `MediaQuery` when you care about the space
  a widget actually has, not the whole screen.
- `MediaQuery.sizeOf(context)` / `.of(context)` — full screen size, orientation,
  text scale, safe-area padding. Use `MediaQuery.sizeOf` (not `.of`) to avoid
  rebuilding on unrelated MediaQuery changes.
- `Wrap` — flow children to the next line instead of overflowing.
- `FractionallySizedBox`, `AspectRatio`, `FittedBox`, `SafeArea` for adaptive sizing.

**Breakpoint convention** (Material 3 window size classes):

```dart
// core/breakpoints.dart
enum FormFactor { phone, tablet, desktop }
FormFactor formFactorFor(double width) =>
    width < 600  ? FormFactor.phone :
    width < 840  ? FormFactor.tablet :
                   FormFactor.desktop;
```

```dart
// adapt with LayoutBuilder, not a fixed width
LayoutBuilder(
  builder: (context, constraints) {
    final factor = formFactorFor(constraints.maxWidth);
    return switch (factor) {
      FormFactor.phone   => const _SettingsList(),                    // single column
      FormFactor.tablet ||
      FormFactor.desktop => Row(children: const [                     // master-detail
          Expanded(flex: 2, child: _SettingsList()),
          Expanded(flex: 3, child: _SettingsDetail()),
        ]),
    };
  },
)
```

**Responsive rules**
- Never hardcode screen-sized pixel values (`width: 375`). Use `Expanded`/`Flexible`,
  fractions, or breakpoints.
- Wrap scrollable/edge content in `SafeArea`.
- Respect `MediaQuery.textScalerOf` — don't clamp text into fixed-height boxes.
- One breakpoint set in `core/`, reused everywhere. Don't sprinkle magic numbers.
