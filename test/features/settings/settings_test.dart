import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stufe/core/result/result.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/settings/domain/repositories/settings_repository.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';

import '../../helpers/widget_harness.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  setUpAll(() => registerFallbackValue(const Settings()));

  group('SettingsCubit', () {
    blocTest<SettingsCubit, Settings>(
      'Given a change, when updated, then the new settings are emitted once',
      build: () => SettingsCubit(MemorySettingsRepository()),
      act: (c) => c.update((s) => s.copyWith(newItemsPerDay: 15)),
      expect: () => [const Settings(newItemsPerDay: 15)],
    );

    blocTest<SettingsCubit, Settings>(
      'Given the current value, when the same change is made, then nothing '
      'is emitted',
      build: () => SettingsCubit(MemorySettingsRepository()),
      seed: () => const Settings(newItemsPerDay: 15),
      act: (c) => c.update((s) => s.copyWith(newItemsPerDay: 15)),
      expect: () => <Settings>[],
    );

    test('Given a change, when updated, then it is saved', () async {
      final repo = MemorySettingsRepository();
      final cubit = SettingsCubit(repo);

      await cubit.update((s) => s.copyWith(newItemsPerDay: 15));

      expect(repo.value.newItemsPerDay, 15);
    });

    test('Given an identical change, when updated, then nothing is '
        'saved', () async {
      final repo = _MockSettingsRepository();
      final cubit = SettingsCubit(repo);

      await cubit.update((s) => s);

      verifyNever(() => repo.save(any()));
    });

    test(
      'Given saved settings, when loaded, then they become the state',
      () async {
        final repo = MemorySettingsRepository()
          ..value = const Settings(typingStrictness: TypingStrictness.lenient);
        final cubit = SettingsCubit(repo);

        await cubit.load();

        expect(cubit.state.typingStrictness, TypingStrictness.lenient);
      },
    );

    test('Given storage fails, when loaded, then the defaults stay', () async {
      final repo = _MockSettingsRepository();
      when(repo.load).thenAnswer((_) async => const Err(StorageFailure('x')));
      final cubit = SettingsCubit(repo);

      await cubit.load();

      expect(cubit.state, const Settings());
    });

    test('Given a backup, when replaced, then it is saved as is', () async {
      final repo = MemorySettingsRepository();
      final cubit = SettingsCubit(repo);
      const restored = Settings(weeklyTarget: 4, reminderOfferShown: true);

      await cubit.replace(restored);

      expect(repo.value, restored);
    });
  });

  group('Settings.fromMap', () {
    test('Given an empty map, then every value is the default', () {
      expect(Settings.fromMap(const {}), const Settings());
    });

    test('Given too many new items a day, then it is clamped to the max', () {
      final s = Settings.fromMap(const {'newItemsPerDay': 99});
      expect(s.newItemsPerDay, Settings.newItemsRange.max);
    });

    test(
      'Given a retention below the range, then it is clamped to the min',
      () {
        final s = Settings.fromMap(const {'desiredRetention': 0.5});
        expect(s.desiredRetention, Settings.retentionRange.min);
      },
    );

    test('Given an unknown strictness, then it falls back to normal', () {
      final s = Settings.fromMap(const {'typingStrictness': 'nonsense'});
      expect(s.typingStrictness, TypingStrictness.normal);
    });

    test('Given a value of the wrong type, then the default is kept', () {
      final s = Settings.fromMap(const {'newItemsPerDay': 'ten'});
      expect(s.newItemsPerDay, const Settings().newItemsPerDay);
    });

    test('Given a weekly target above the range, then it is clamped', () {
      final s = Settings.fromMap(const {'weeklyTarget': 12});
      expect(s.weeklyTarget, Settings.weeklyTargetRange.max);
    });

    test('Given an unknown voice source, then it falls back to the phone', () {
      final s = Settings.fromMap(const {'speechSource': 'cloud'});
      expect(s.speechSource, SpeechSource.phone);
    });

    test('Given settings, when written and read back, then they are equal', () {
      const s = Settings(speechSource: SpeechSource.bundled, weeklyTarget: 4);
      expect(Settings.fromMap(s.toMap()), s);
    });
  });

  test('Given no choice, then the voice source is the phone', () {
    expect(const Settings().speechSource, SpeechSource.phone);
  });
}
