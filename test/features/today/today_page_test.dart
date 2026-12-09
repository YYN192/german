import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/text/text_helpers.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/today/presentation/cubit/today_cubit.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import '../../helpers/content_fixture.dart';
import 'today_page_fixtures.dart';

/// The real fonts, so overflow is checked at the shipped metrics. The
/// contrast guideline is in today_page_a11y_test.dart, without them.
Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File('assets/fonts/$f.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void main() {
  late Curriculum curriculum;

  setUpAll(() async {
    curriculum = await loadRealCurriculum();
    await _font('StufeSans', ['StufeSans-Regular', 'StufeSans-SemiBold']);
    await _font('StufeSerifDisplay', [
      'SourceSerif4Display-Medium',
      'SourceSerif4Display-SemiBold',
    ]);
  });

  Future<void> pumpState(
    WidgetTester tester,
    TodayState state, {
    Size size = const Size(360, 800),
    double scale = 1,
    bool dark = false,
  }) => pumpToday(
    tester,
    state,
    curriculum: curriculum,
    size: size,
    scale: scale,
    dark: dark,
  );

  for (final (name, state, phrase) in todayStates) {
    for (final size in const [Size(360, 800), Size(1200, 800)]) {
      for (final scale in const [1.0, 2.0]) {
        for (final dark in const [false, true]) {
          final label =
              '${size.width.toInt()} dp, ${scale}x, '
              '${dark ? 'dark' : 'light'}';
          testWidgets('Given "$name" at $label, then it renders its copy '
              'without overflow', (tester) async {
            await pumpState(
              tester,
              state,
              size: size,
              scale: scale,
              dark: dark,
            );
            expect(tester.takeException(), isNull);
            // Copy carries no-break spaces (nb, balanceTail): compare without.
            expect(
              find.byWidgetPredicate(
                (w) =>
                    w is RichText &&
                    w.text
                        .toPlainText()
                        .replaceAll('\u00a0', ' ')
                        .contains(phrase),
              ),
              findsWidgets,
            );
          });
        }
      }
    }
  }

  testWidgets('Given the normal plan at 2.0x on 360 x 800, then the primary '
      'button is fully on screen without scrolling', (tester) async {
    await pumpState(tester, todayStates[1].$2, scale: 2);
    final rect = tester.getRect(find.byKey(TodayPage.primaryKey));
    expect(rect.bottom, lessThanOrEqualTo(800));
    // The greeting is dropped at large text.
    expect(find.text('Guten Abend!'), findsNothing);
  });

  testWidgets('Given the first run, then no zero counts, no week and no '
      'disabled control', (tester) async {
    await pumpState(tester, todayStates[0].$2);
    expect(find.textContaining('0 reviews'), findsNothing);
    expect(find.text(S.weekTitle), findsNothing);
    final buttons = tester.widgetList<ButtonStyleButton>(
      find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );
    expect(buttons.every((b) => b.onPressed != null), isTrue);
    expect(find.text(S.btnBegin), findsOneWidget);
  });

  testWidgets('Given the finished state, then no disabled button, no "0 '
      'min", the tomorrow line and the extras', (tester) async {
    await pumpState(tester, todayStates[7].$2);
    expect(find.textContaining('0 min'), findsNothing);
    expect(find.byKey(TodayPage.primaryKey), findsNothing);
    expect(
      find.textContaining(nb('Tomorrow: about 18 reviews')),
      findsOneWidget,
    );
    expect(find.text(S.ifYouWantMore), findsOneWidget);
    expect(find.text(S.practiseSlipping(1)), findsOneWidget);
  });

  testWidgets('Given the week and the course, then TalkBack hears one '
      'sentence for each, never dots', (tester) async {
    final handle = tester.ensureSemantics();
    // Wide, so the record column is on screen (lists build lazily).
    await pumpState(tester, todayStates[1].$2, size: const Size(1200, 800));
    expect(
      find.bySemanticsLabel('This week: studied on Monday. 1 of 5 days.'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Unit 1, step 7 of 19, Which nouns are die, 38 percent secure',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('12 reviews, not done'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('Given the first run, then TalkBack reads the page in order: '
      'settings, header, hero, Begin, explainer, course', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpState(tester, todayStates[0].$2);
    final labels = [
      for (final n in tester.semantics.simulatedAccessibilityTraversal())
        if (n.label.isNotEmpty || n.tooltip.isNotEmpty)
          '${n.label}${n.tooltip}'.replaceAll('\u00a0', ' '),
    ];
    int at(String part) => labels.indexWhere((l) => l.contains(part));
    // The app bar (Today, settings) comes first, as on every tab.
    const streak = '0 ${S.streakLabel}';
    expect(at(S.settings), lessThan(at(streak)));
    expect(at(streak), lessThan(at(S.firstRunHero)));
    expect(at(S.firstRunHero), lessThan(at(S.btnBegin)));
    expect(at(S.btnBegin), lessThan(at('Each day, Stufe')));
    expect(at('Each day, Stufe'), lessThan(at('Unit 1, step 1')));
    handle.dispose();
  });

  testWidgets('Given German on the header, then it is marked German for '
      'TalkBack and can be heard', (tester) async {
    await pumpState(tester, todayStates[1].$2);
    final date = tester.widget<Text>(find.text('Dienstag, 6. Oktober'));
    expect(date.locale, const Locale('de'));
    expect(find.byTooltip(S.hearInGerman), findsOneWidget);
  });

  testWidgets('Given a 12-day streak and 1,240 XP, then the header shows '
      'both and TalkBack reads each as one phrase', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpState(tester, todayStates[1].$2);
    expect(
      tester.getSemantics(find.byKey(const Key('today-streak'))).label,
      '12 ${S.streakLabel}',
    );
    expect(
      tester.getSemantics(find.byKey(const Key('today-xp'))).label,
      '1,240 ${S.xpLabel}',
    );
    handle.dispose();
  });
}
