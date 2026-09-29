import 'package:flutter/material.dart';

import 'package:stufe/core/l10n/strings.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text(S.progress)));
}
