// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/app.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/features/library/presentation/pages/word_detail_page.dart';
import 'package:stufe/features/practice/presentation/exercises/common.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import '../helpers/fakes.dart';
import '../helpers/finders.dart';
import '../helpers/pump.dart';

Future<TestApp> openLibrary(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size * tester.view.devicePixelRatio;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final app = (await tester.runAsync(setUpApp))!;
  await tester.pumpWidget(const StufeApp());
  await pumpUntil(tester, find.byKey(TodayPage.primaryKey));
  await tester.tap(find.byIcon(Icons.menu_book_outlined).last);
  await pumpUntil(tester, find.textContaining('entries'));
  return app;
}

void main() {
  testWidgets('Given the Library, when the learner searches, opens a word '
      'and saves a memory hook, then it is stored', (tester) async {
    await openLibrary(tester);
    await tester.enterText(find.byType(TextField), 'Kind');
    await tester.pump();
    await tester.tap(find.text('Kind').last);
    await pumpUntil(tester, find.text('Your memory hook'));
    expect(find.text('das Kind'), findsWidgets);
    await tester.scrollUntilVisible(
      find.textContaining('Not studied yet'),
      300,
      scrollable: find.byType(Scrollable).last,
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Your memory hook'),
      'A KIND child',
    );
    await tester.pump();
    await tester.tap(find.text('Save hook'));
    await pumpUntil(tester, find.text('Saved.'));
    final hooks = await tester.runAsync(
      () => sl<StudyRepository>().mnemonics(),
    );
    expect(hooks!.requireValue['noun-kind'], 'A KIND child');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Given a search with exactly one match, then the count reads '
      '"1 entry", not "1 entries"', (tester) async {
    await openLibrary(tester);
    await tester.enterText(find.byType(TextField), 'Eltern');
    await tester.pump();
    expect(findText('1 entry'), findsOneWidget);
    expect(findText('1 entries'), findsNothing);
  });

  testWidgets('Given the filters sheet, when "der" is chosen, then only der '
      'nouns are listed and the chip can remove it', (tester) async {
    await openLibrary(tester);
    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'der'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'der'));
    await tester.pump();
    await tester.ensureVisible(findTextContaining('Show '));
    await tester.tap(findTextContaining('Show '));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, 'der'), findsOneWidget);
    expect(find.text('Kind'), findsNothing);
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(InputChip, 'der'),
        matching: find.byIcon(Icons.clear),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, 'der'), findsNothing);
  });

  testWidgets('Given Tables and the Sound lab, when opened, then letters '
      'play, and a minimal-pair trial can be answered', (tester) async {
    final app = await openLibrary(tester);
    await tester.tap(find.text('Tables'));
    await pumpUntil(tester, find.text('Alphabet'));
    await tester.tap(find.bySemanticsLabel(RegExp(r'^A: ')).first);
    await tester.pump();
    expect(app.tts.spoken, isNotEmpty);
    for (final tab in ['Sounds', 'Verbs', 'Pronouns']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: tab);
    }
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sound lab'));
    await pumpUntil(tester, find.text('Alphabet speller'));
    await tester.enterText(find.byType(TextField), 'Haus');
    await tester.tap(find.byTooltip('Spell it'));
    await tester.pump();
    expect(find.textContaining('Ha – A – U'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));

    await tester.tap(find.text('Start'));
    await pumpUntil(tester, find.text('Which word did you hear?'));
    await tester.tap(find.byType(ChoiceButton).first);
    await pumpUntil(tester, find.text('Next'));
    await tester.tap(find.text('Next'));
    await pumpUntil(tester, find.text('Which word did you hear?'));
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Given a 360 dp phone at 1.6× text, then the Library, a verb '
      'page, Tables and the Sound lab lay out without overflow', (
    tester,
  ) async {
    await openLibrary(tester, size: const Size(360, 640), textScale: 1.6);
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byType(TextField), 'lesen');
    await tester.pump();
    final tile = find.widgetWithText(ListTile, 'lesen');
    await tester.scrollUntilVisible(
      tile,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await pumpUntil(tester, find.byType(WordDetailPage));
    await tester.scrollUntilVisible(
      find.text('Your cards'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    for (final page in ['Tables', 'Sound lab']) {
      // The list is still scrolled down from the search.
      await tester.ensureVisible(find.text(page));
      await tester.pumpAndSettle();
      await tester.tap(find.text(page));
      await tester.pumpAndSettle();
      expect(find.byType(BackButton), findsOneWidget, reason: page);
      expect(tester.takeException(), isNull, reason: page);
      if (page == 'Tables') {
        for (final tab in ['Sounds', 'Verbs', 'Pronouns']) {
          await tester.tap(find.text(tab));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: tab);
        }
      }
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('Given "My card", when a noun is added, then it shows under My '
      'cards and can be deleted again', (tester) async {
    await openLibrary(tester);
    await tester.tap(find.text('My card'));
    await pumpUntil(tester, find.text('New card'));

    // Saving an empty form names what is missing.
    await tester.tap(find.text('Add card'));
    await pumpUntil(tester, find.text('Choose der, die or das.'));

    await tester.tap(find.widgetWithText(ChoiceChip, 'der'));
    await tester.enterText(find.widgetWithText(TextField, 'Noun'), 'Zug');
    await tester.enterText(
      find.widgetWithText(TextField, 'Plural (optional)'),
      'Züge',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Meaning in English'),
      'train',
    );
    await tester.tap(find.text('Add card'));
    await pumpUntil(tester, findText('My cards · 1'));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Show'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Zug'));
    await pumpUntil(tester, find.byTooltip('Delete my card'));
    await tester.tap(find.byTooltip('Delete my card'));
    await pumpUntil(tester, find.text('Delete der Zug?'));
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await pumpUntil(tester, find.text('Nothing matches.'));
    expect(findText('My cards · 1'), findsNothing);
  });

  testWidgets('Given typed input on the card form, when Back is pressed, '
      'then it asks before discarding; with nothing to lose it just closes', (
    tester,
  ) async {
    await openLibrary(tester);
    Future<void> openForm() async {
      await tester.tap(find.text('My card'));
      await pumpUntil(tester, find.text('New card'));
    }

    final noun = find.widgetWithText(TextField, 'Noun');

    // Typed and deleted again: nothing to lose, so Back just closes.
    // (System back, gesture or button, goes through the route's PopScope.)
    await openForm();
    await tester.enterText(noun, 'Zug');
    await tester.pump();
    await tester.enterText(noun, '');
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard this card?'), findsNothing);
    expect(find.text('New card'), findsNothing);

    // Typed: Back asks; "Keep editing" keeps the text, "Discard" closes.
    await openForm();
    await tester.enterText(noun, 'Zug');
    await tester.pump();
    await tester.binding.handlePopRoute();
    await pumpUntil(tester, find.text('Discard this card?'));
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'Zug'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await pumpUntil(tester, find.text('Discard this card?'));
    await tester.tap(find.widgetWithText(FilledButton, 'Discard'));
    await tester.pumpAndSettle();
    expect(find.text('New card'), findsNothing);

    // Untouched: no question either.
    await openForm();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard this card?'), findsNothing);
    expect(find.text('New card'), findsNothing);
  });

  testWidgets('Given a 360 dp phone at 1.6× text, then the card form lays '
      'out without overflow in both modes', (tester) async {
    await openLibrary(tester, size: const Size(360, 640), textScale: 1.6);
    await tester.tap(find.text('My card'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Flashcard'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'Front (German)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Given a 1280-dp-wide screen, when a word is opened, then its '
      'page is no wider than a comfortable reading width', (tester) async {
    await openLibrary(tester, size: const Size(1280, 800));
    await tester.enterText(find.byType(TextField), 'Kind');
    await tester.pump();
    await tester.tap(find.text('Kind').last);
    await pumpUntil(tester, find.text('Your memory hook'));

    final width = tester
        .getSize(find.widgetWithText(TextField, 'Your memory hook'))
        .width;

    expect(width, lessThanOrEqualTo(StufeTokens.readingMaxWidth));
  });
}
