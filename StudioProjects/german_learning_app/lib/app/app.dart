import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:stufe/app/router.dart';
import 'package:stufe/core/theme/app_theme.dart';

class StufeApp extends StatefulWidget {
  const StufeApp({super.key});

  @override
  State<StufeApp> createState() => _StufeAppState();
}

class _StufeAppState extends State<StufeApp> {
  late final GoRouter _router = buildRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Stufe',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: _router,
    );
  }
}
