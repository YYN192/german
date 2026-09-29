import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:stufe/core/l10n/strings.dart';

/// Library routes (word detail, tables, sound lab), filled in with M6.
List<RouteBase> libraryRoutes(GlobalKey<NavigatorState> root) => [
  GoRoute(
    path: 'word/:id',
    parentNavigatorKey: root,
    builder: (context, state) =>
        Scaffold(appBar: AppBar(title: Text(state.pathParameters['id']!))),
  ),
];

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text(S.library)));
}
