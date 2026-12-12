// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:stufe/app/di.dart';
import 'package:stufe/app/routes.dart';
import 'package:stufe/app/shell_page.dart';
import 'package:stufe/core/events/progress_changes.dart';
import 'package:stufe/core/widgets/reload_when_shown.dart';
import 'package:stufe/features/backup/presentation/cubit/backup_cubit.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/learn/presentation/cubit/course_cubit.dart';
import 'package:stufe/features/learn/presentation/pages/course_page.dart';
import 'package:stufe/features/learn/presentation/pages/guide_page.dart';
import 'package:stufe/features/learn/presentation/pages/topic_page.dart';
import 'package:stufe/features/library/presentation/cubit/library_cubit.dart';
import 'package:stufe/features/library/presentation/pages/library_page.dart';
import 'package:stufe/features/library/presentation/pages/library_pages.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/practice/presentation/pages/session_page.dart';
import 'package:stufe/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:stufe/features/progress/presentation/pages/progress_page.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/settings/presentation/pages/settings_pages.dart';
import 'package:stufe/features/srs/domain/entities/attempt_log.dart';
import 'package:stufe/features/today/presentation/cubit/today_cubit.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

final _rootKey = GlobalKey<NavigatorState>();

GoRouter buildRouter() {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.today,
    routes: [
      StatefulShellRoute(
        builder: (context, state, shell) => ShellPage(shell: shell),
        navigatorContainerBuilder: (context, shell, children) => FadingBranches(
          currentIndex: shell.currentIndex,
          children: children,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.today,
                builder: (context, state) => BlocProvider(
                  create: (_) => TodayCubit(
                    repo: sl(),
                    curriculum: sl(),
                    settings: () => sl<SettingsCubit>().state,
                    clock: sl(),
                    unlocker: sl(),
                    scheduler: sl(),
                    changes: sl<ProgressChanges>().stream,
                  )..load(),
                  child: const ReloadWhenShown<TodayCubit>(child: TodayPage()),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.learn,
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<CourseCubit>()..load(),
                  child: const ReloadWhenShown<CourseCubit>(
                    child: CoursePage(),
                  ),
                ),
                routes: [
                  GoRoute(
                    path: 'topic/:id',
                    builder: (context, state) => BlocProvider(
                      create: (_) => sl<CourseCubit>()..load(),
                      child: ReloadWhenShown<CourseCubit>(
                        child: TopicPage(topicId: state.pathParameters['id']!),
                      ),
                    ),
                    routes: [
                      GoRoute(
                        path: 'guide',
                        parentNavigatorKey: _rootKey,
                        builder: (context, state) =>
                            GuidePage(topicId: state.pathParameters['id']!),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.library,
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<LibraryCubit>()..load(),
                  child: const ReloadWhenShown<LibraryCubit>(
                    child: LibraryPage(),
                  ),
                ),
                routes: libraryRoutes(_rootKey),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.progress,
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<ProgressCubit>()..load(),
                  child: const ReloadWhenShown<ProgressCubit>(
                    child: ProgressPage(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/session',
        parentNavigatorKey: _rootKey,
        builder: (context, state) {
          final q = state.uri.queryParameters;
          final kind =
              SessionKind.values
                  .where((k) => k.name == q['kind'])
                  .firstOrNull ??
              SessionKind.general;
          return BlocProvider(
            create: (_) => sl<SessionBloc>()
              ..add(
                SessionStarted(
                  kind: kind,
                  topicId: q['topic'],
                  limit: int.tryParse(q['limit'] ?? ''),
                  itemIds: [
                    for (final id in (q['items'] ?? '').split(','))
                      if (id.isNotEmpty) id,
                  ],
                ),
              ),
            child: Builder(
              builder: (context) => SessionView(onExit: () => context.pop()),
            ),
          );
        },
      ),
      GoRoute(
        path: Routes.settings,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => BlocProvider(
          create: (_) => sl<BackupCubit>(),
          child: const SettingsPage(),
        ),
        routes: settingsRoutes(_rootKey),
      ),
    ],
  );
}

/// Kept for pages that need the curriculum without DI lookups.
CurriculumStore curriculumOf(BuildContext context) =>
    context.read<CurriculumStore>();
