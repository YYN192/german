import 'dart:ui';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every semantics node on screen, depth first.
List<SemanticsNode> semanticsNodes(WidgetTester tester) {
  final nodes = <SemanticsNode>[];
  void visit(SemanticsNode n) {
    nodes.add(n);
    n.visitChildren((c) {
      visit(c);
      return true;
    });
  }

  for (final view in tester.binding.renderViews) {
    if (view.owner?.semanticsOwner?.rootSemanticsNode case final root?) {
      visit(root);
    }
  }
  return nodes;
}

/// The Android accessibility guidelines on what is on screen, and every
/// button TalkBack announces can be pressed.
Future<void> checkTalkBack(WidgetTester tester, String screen) async {
  await expectLater(
    tester,
    meetsGuideline(androidTapTargetGuideline),
    reason: '$screen: tap targets ≥ 48 dp',
  );
  await expectLater(
    tester,
    meetsGuideline(labeledTapTargetGuideline),
    reason: '$screen: every tap target has a label',
  );
  await expectLater(
    tester,
    meetsGuideline(textContrastGuideline),
    reason: '$screen: text contrast',
  );
  expectButtonsActivatable(tester, screen);
}

/// Fails if TalkBack announces an enabled button it cannot press: a
/// `Semantics(button: true, excludeSemantics: true)` around an InkWell drops
/// the InkWell's tap unless it is given back (#10).
void expectButtonsActivatable(WidgetTester tester, String screen) {
  final dead = [
    for (final n in semanticsNodes(tester))
      if (n.getSemanticsData() case final d
          when d.flagsCollection.isButton &&
              d.flagsCollection.isEnabled != Tristate.isFalse &&
              !d.hasAction(SemanticsAction.tap))
        '"${d.label}"',
  ];
  expect(dead, isEmpty, reason: '$screen: buttons TalkBack cannot press');
}

/// The German parts of the node labelled [label] (its LocaleStringAttribute
/// ranges), so a test can check TalkBack reads them with a German voice.
List<String> germanParts(WidgetTester tester, Pattern label) {
  final node = semanticsNodes(tester).firstWhere(
    (n) => label.allMatches(n.label).isNotEmpty,
    orElse: () => throw StateError('no node labelled $label'),
  );
  final a = node.getSemanticsData().attributedLabel;
  return [
    for (final x in a.attributes.whereType<LocaleStringAttribute>())
      if (x.locale.languageCode == 'de')
        a.string.substring(x.range.start, x.range.end),
  ];
}
