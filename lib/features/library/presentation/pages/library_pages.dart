// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:stufe/app/di.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/library/presentation/cubit/my_card_cubit.dart';
import 'package:stufe/features/library/presentation/cubit/sound_lab_cubit.dart';
import 'package:stufe/features/library/presentation/cubit/word_detail_cubit.dart';
import 'package:stufe/features/library/presentation/pages/my_card_page.dart';
import 'package:stufe/features/library/presentation/pages/sound_lab_page.dart';
import 'package:stufe/features/library/presentation/pages/tables_page.dart';
import 'package:stufe/features/library/presentation/pages/word_detail_page.dart';

/// Library sub-pages, full screen above the tab bar.
List<RouteBase> libraryRoutes(GlobalKey<NavigatorState> root) => [
  GoRoute(
    path: 'word/:id',
    parentNavigatorKey: root,
    builder: (context, state) => BlocProvider(
      create: (_) =>
          sl<WordDetailCubit>(param1: state.pathParameters['id'])..load(),
      child: const WordDetailPage(),
    ),
  ),
  GoRoute(
    path: 'new-card',
    parentNavigatorKey: root,
    builder: (context, state) => BlocProvider(
      create: (_) => sl<MyCardCubit>(),
      child: const MyCardPage(),
    ),
  ),
  GoRoute(
    path: 'card/:id/edit',
    parentNavigatorKey: root,
    builder: (context, state) {
      final id = state.pathParameters['id']!;
      return BlocProvider(
        create: (_) => sl<MyCardCubit>(param1: id),
        child: MyCardPage(initial: sl<CurriculumStore>().current.item(id)),
      );
    },
  ),
  GoRoute(
    path: 'tables',
    parentNavigatorKey: root,
    builder: (context, state) => const TablesPage(),
  ),
  GoRoute(
    path: 'soundlab',
    parentNavigatorKey: root,
    builder: (context, state) => BlocProvider(
      create: (_) => sl<SoundLabCubit>(),
      child: const SoundLabPage(),
    ),
  ),
];
