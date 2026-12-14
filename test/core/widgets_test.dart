// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide Evaluation;
import 'package:stufe/core/text/diff.dart';
import 'package:stufe/core/theme/app_theme.dart';
import 'package:stufe/core/widgets/diff_text.dart';
import 'package:stufe/core/widgets/gender_badge.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/core/widgets/umlaut_key_row.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/domain/usecases/session_usecases.dart';
import 'package:stufe/features/practice/presentation/widgets/feedback_panel.dart';

import '../helpers/content_fixture.dart';
import '../helpers/talkback.dart';
import '../helpers/widget_harness.dart';

Widget _app(Widget child, {bool genderColors = true}) => MaterialApp(
  theme: AppTheme.light(genderColors: genderColors),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  group('GenderBadge', () {
    testWidgets('Given each gender, then TalkBack hears the gender and the '
        'article, not a colour', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (g, plural, label) in [
        (Gender.masculine, false, 'masculine, der'),
        (Gender.feminine, false, 'feminine, die'),
        (Gender.neuter, false, 'neuter, das'),
        (null, true, 'plural, die'),
      ]) {
        await tester.pumpWidget(_app(GenderBadge(gender: g, plural: plural)));
        expect(find.bySemanticsLabel(label), findsOneWidget);
      }
      handle.dispose();
    });

    testWidgets('Given a badge, then TalkBack reads the article with a '
        'German voice and the gender with the English one (#10)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(const GenderBadge(gender: Gender.neuter)));
      expect(germanParts(tester, 'neuter, das'), ['das']);
      handle.dispose();
    });

    testWidgets('Given gender colours off, then the article text still '
        'shows', (tester) async {
      await tester.pumpWidget(
        _app(const GenderBadge(gender: Gender.neuter), genderColors: false),
      );
      expect(find.text('das'), findsOneWidget);
    });
  });

  group('GermanText', () {
    testWidgets('Given German text, then its semantics carry the German '
        'locale, so TalkBack switches voice (#10)', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(const GermanText('die Ameise')));
      expect(germanParts(tester, 'die Ameise'), ['die Ameise']);
      handle.dispose();
    });
  });

  group('UmlautKeyRow', () {
    TextEditingController midCursor() {
      final c = TextEditingController(text: 'Mdchen')
        ..selection = const TextSelection.collapsed(offset: 1);
      insertAtCursor(c, 'ä');
      return c;
    }

    test('Given a cursor in the middle, then the letter goes there', () {
      expect(midCursor().text, 'Mädchen');
    });

    test('Given a cursor in the middle, then the cursor moves after the '
        'letter', () {
      expect(midCursor().selection.baseOffset, 2);
    });

    test('Given a selection, then it is replaced by the letter', () {
      final c = TextEditingController(text: 'Muller')
        ..selection = const TextSelection(baseOffset: 1, extentOffset: 2);

      insertAtCursor(c, 'ü');

      expect(c.text, 'Müller');
    });

    test('Given no cursor, then the letter is appended', () {
      final c = TextEditingController(text: 'gro');

      insertAtCursor(c, 'ß');

      expect(c.text, 'groß');
    });

    test('Given an empty field, then the letter becomes the text', () {
      final c = TextEditingController();

      insertAtCursor(c, 'Ü');

      expect(c.text, 'Ü');
    });

    for (final width in [296.0, 328.0, 343.0]) {
      testWidgets('Given a ${width.round()} dp row (a 360 or 375 dp phone), '
          'then every key is a 48 dp tap target (#10)', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(
            SizedBox(
              width: width,
              child: UmlautKeyRow(controller: TextEditingController()),
            ),
          ),
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        handle.dispose();
      });
    }

    testWidgets('Given the key row, then a capital key says "capital", so '
        'TalkBack users can tell ä from Ä (#10)', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(UmlautKeyRow(controller: TextEditingController())),
      );
      expect(find.bySemanticsLabel('Insert ä'), findsOneWidget);
      expect(find.bySemanticsLabel('Insert capital Ä'), findsOneWidget);
      expect(find.bySemanticsLabel('Insert ß'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('Given the key row, when ö is tapped, then it is typed into '
        'the field', (tester) async {
      final c = TextEditingController(text: 'sch')
        ..selection = const TextSelection.collapsed(offset: 3);
      await tester.pumpWidget(
        _app(SizedBox(width: 360, child: UmlautKeyRow(controller: c))),
      );
      await tester.tap(find.text('ö'));
      await tester.pump();
      expect(c.text, 'schö');
    });
  });

  group('FeedbackPanel', () {
    late Curriculum c;
    setUpAll(() async => c = await loadRealCurriculum());

    testWidgets('Given a wrong answer, then "Not quite", the diff of the '
        'answer, the reason and the override are shown', (tester) async {
      final wrong = Wrong(
        expected: 'Mädchen',
        reason: 'Umlaut: ä',
        diff: diffChars('Mädchen', 'Madchen'),
      );
      var overridden = false;
      var continued = false;
      await pumpWithProviders(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: FeedbackPanel(
            pending: PendingAttempt(
              exercise: const FlashcardExercise(
                itemId: 'noun-kind',
                card: null,
                front: 'x',
                back: 'y',
              ),
              evaluation: wrong,
              responseMs: 1000,
              firstAttempt: true,
              graded: true,
            ),
            canOverride: true,
            onContinue: () => continued = true,
            onOverride: () => overridden = true,
            onRule: () {},
          ),
        ),
        curriculum: c,
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Not quite'), findsOneWidget);
      expect(find.byType(DiffText), findsOneWidget);
      expect(find.textContaining('Umlaut'), findsOneWidget);
      // A wrong first attempt still earns 2 XP (xpFor).
      expect(
        tester.widget<Text>(find.byKey(const Key('feedback-xp'))).data,
        '+2\u00A0XP',
      );
      await tester.tap(find.text('I knew it'));
      expect(overridden, isTrue);
      await tester.tap(find.text('Continue'));
      expect(continued, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Given a diff, then the typed answer is read out as '
        '"Your answer" and extra letters are struck through', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(DiffText(diff: diffChars('Kind', 'Kinnd'))));
      expect(find.bySemanticsLabel('Your answer: Kinnd'), findsOneWidget);
      expect(find.bySemanticsLabel('Correct answer: Kind'), findsOneWidget);
      expect(germanParts(tester, 'Your answer: Kinnd'), ['Kinnd']);
      final rich = tester.widgetList<RichText>(find.byType(RichText)).first;
      final spans = <TextSpan>[];
      rich.text.visitChildren((s) {
        if (s is TextSpan && s.text != null) {
          spans.add(s);
        }
        return true;
      });
      expect(
        spans.any((s) => s.style?.decoration == TextDecoration.lineThrough),
        isTrue,
      );
      handle.dispose();
    });
  });
}
