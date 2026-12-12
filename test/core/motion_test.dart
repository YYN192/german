// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/theme/motion.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';

Widget _app({required bool still, required bool wrong}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: still),
    child: ShakeWhen(active: wrong, child: const Text('x')),
  ),
);

void main() {
  testWidgets('Given normal motion, when an answer turns wrong, then it '
      'shakes once and comes to rest within the slow token', (tester) async {
    await tester.pumpWidget(_app(still: false, wrong: false));
    await tester.pump(Duration.zero);
    await tester.pumpWidget(_app(still: false, wrong: true));
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(StufeTokens.slow);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('Given "Remove animations" in the system, when an answer turns '
      'wrong, then nothing moves', (tester) async {
    await tester.pumpWidget(_app(still: true, wrong: false));
    await tester.pumpWidget(_app(still: true, wrong: true));
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.hasRunningAnimations, isFalse);
  });
}
