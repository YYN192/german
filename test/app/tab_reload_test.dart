import 'package:bloc/bloc.dart';
// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/app/app.dart';
import 'package:stufe/app/di.dart';
import 'package:stufe/core/events/progress_changes.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';
import 'package:stufe/features/today/presentation/pages/today_page.dart';

import '../helpers/fakes.dart';
import '../helpers/gated_repository.dart';
import '../helpers/pump.dart';

class _Counter extends Cubit<int> with ReloadsOnProgressChange<int> {
  _Counter(Stream<void> changes) : super(0) {
    reloadOn(changes);
  }

  @override
  Future<void> reload() async => emit(state + 1);
}

/// W3: a finished session used to reload all four tabs at once.
void main() {
  group('ReloadsOnProgressChange', () {
    late ProgressChanges changes;
    late _Counter counter;

    setUp(() {
      changes = ProgressChanges();
      counter = _Counter(changes.stream);
    });

    tearDown(() async {
      await counter.close();
      await changes.dispose();
    });

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('Given a screen that never reports, when progress changes, then '
        'it reloads at once', () async {
      changes.notify();
      await settle();
      expect(counter.state, 1);
    });

    test('Given a hidden screen, when progress changes twice, then it '
        'reloads once, when it is shown again', () async {
      counter.setShown(shown: false);
      changes
        ..notify()
        ..notify();
      await settle();
      expect(counter.state, 0);

      counter.setShown(shown: true);
      await settle();
      expect(counter.state, 1);

      // Nothing new since: showing it again does not reload.
      counter
        ..setShown(shown: false)
        ..setShown(shown: true);
      await settle();
      expect(counter.state, 1);
    });
  });

  testWidgets('Given the app, when progress changes while Progress is an '
      'inactive tab, then Progress reloads only when it is opened', (
    tester,
  ) async {
    late GatedStudyRepository repo;
    await tester.runAsync(() async {
      await setUpApp();
      repo = GatedStudyRepository(sl<StudyRepository>());
      await sl.unregister<StudyRepository>();
      sl.registerSingleton<StudyRepository>(repo);
    });
    await tester.pumpWidget(const StufeApp());
    await pumpUntil(tester, find.byKey(TodayPage.primaryKey));

    Future<void> openTab(String label) async {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
      );
      await pumpUntil(tester, find.byType(Scaffold));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }

    await openTab('Progress');
    await pumpUntil(tester, find.text('True retention'));
    expect(repo.retentionReads, 1);

    await openTab('Today');
    sl<ProgressChanges>()
      ..notify()
      ..notify();
    await openTab('Today');
    expect(repo.retentionReads, 1, reason: 'Progress is hidden');

    await openTab('Progress');
    expect(repo.retentionReads, 2, reason: 'shown again: one reload');

    sl<ProgressChanges>().notify();
    await openTab('Progress');
    expect(repo.retentionReads, 3, reason: 'visible: reloads at once');
    expect(tester.takeException(), isNull);
  });
}
