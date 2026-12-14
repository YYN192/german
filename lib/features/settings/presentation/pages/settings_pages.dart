import 'dart:async';

import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:stufe/app/routes.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/theme/stufe_type.dart';
import 'package:stufe/core/widgets/gender_badge.dart';
import 'package:stufe/core/widgets/system_insets.dart';
import 'package:stufe/features/backup/presentation/widgets/backup_section.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/settings/domain/entities/settings.dart';
import 'package:stufe/features/settings/domain/services/reminder_scheduler.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/speech/domain/services/speech_recognizer.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';

List<RouteBase> settingsRoutes(GlobalKey<NavigatorState> root) => [
  GoRoute(
    path: 'about',
    parentNavigatorKey: root,
    builder: (context, state) => const AboutPage(),
  ),
  GoRoute(
    path: 'debug/content',
    parentNavigatorKey: root,
    builder: (context, state) => const ContentStatsPage(),
  ),
  GoRoute(
    path: 'debug/glyphs',
    parentNavigatorKey: root,
    builder: (context, state) => const GlyphTestPage(),
  ),
];

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      StufeTokens.lg,
      StufeTokens.xl,
      StufeTokens.lg,
      StufeTokens.sm,
    ),
    child: Text(
      text,
      // Eyebrow: real small caps from the font, not upper-cased text.
      style: Theme.of(context).textTheme.labelSmall,
    ),
  );
}

/// All settings (§3.6).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const speakingKey = Key('speaking-exercises');

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final speech = context.watch<SpeechAvailabilityCubit>().state;
    final cubit = context.read<SettingsCubit>();
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    void set(Settings Function(Settings) f) => cubit.update(f);

    // A refusal can be undone here; other failures need the phone fixed.
    final micDenied = speech.recognizer.status == RecognizerStatus.denied;
    final recognizerHint = switch (speech.recognizer.status) {
      RecognizerStatus.denied =>
        'Microphone permission was denied. Allow it in Android settings to '
            'use speaking steps.',
      RecognizerStatus.noGerman =>
        'Install German offline speech recognition: Google app → Settings → '
            'Voice → Offline speech recognition → German.',
      RecognizerStatus.unavailable =>
        'No speech recogniser was found on this device.',
      _ =>
        'Optional “Say it” steps. They check what a recogniser understands, '
            'never your schedule.',
    };

    return Scaffold(
      appBar: AppBar(title: const Text(S.settings)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: StufeTokens.xxl)
            .withBottomInset(context),
        children: [
          const _Header('Study'),
          _SliderTile(
            title: 'New items per day',
            value: settings.newItemsPerDay.toDouble(),
            min: 0,
            max: 30,
            divisions: 30,
            label: '${settings.newItemsPerDay}',
            onChanged: (v) => set((s) => s.copyWith(newItemsPerDay: v.round())),
          ),
          _SliderTile(
            title: S.settingsWeeklyTarget,
            subtitle: S.settingsWeeklyTargetSub,
            value: settings.weeklyTarget.toDouble(),
            min: Settings.weeklyTargetRange.min.toDouble(),
            max: Settings.weeklyTargetRange.max.toDouble(),
            divisions:
                Settings.weeklyTargetRange.max - Settings.weeklyTargetRange.min,
            label: '${settings.weeklyTarget}',
            onChanged: (v) => set((s) => s.copyWith(weeklyTarget: v.round())),
          ),
          _SliderTile(
            title: 'Maximum reviews per session',
            value: settings.maxReviewsPerSession.toDouble(),
            min: 20,
            max: 500,
            divisions: 48,
            label: '${settings.maxReviewsPerSession}',
            onChanged: (v) =>
                set((s) => s.copyWith(maxReviewsPerSession: v.round())),
          ),
          _SliderTile(
            title: 'Desired retention',
            subtitle:
                'Higher means more reviews and fewer forgotten words. '
                '0.90 is a good default.',
            value: settings.desiredRetention,
            min: 0.80,
            max: 0.95,
            divisions: 15,
            label: settings.desiredRetention.toStringAsFixed(2),
            onChanged: (v) => set(
              (s) => s.copyWith(
                desiredRetention: double.parse(v.toStringAsFixed(2)),
              ),
            ),
          ),
          ListTile(
            title: const Text('Typing strictness'),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: StufeTokens.sm),
              child: SegmentedButton<TypingStrictness>(
                segments: const [
                  ButtonSegment(
                    value: TypingStrictness.strict,
                    label: Text('Strict'),
                  ),
                  ButtonSegment(
                    value: TypingStrictness.normal,
                    label: Text('Normal'),
                  ),
                  ButtonSegment(
                    value: TypingStrictness.lenient,
                    label: Text('Lenient'),
                  ),
                ],
                selected: {settings.typingStrictness},
                onSelectionChanged: (v) =>
                    set((s) => s.copyWith(typingStrictness: v.first)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: StufeTokens.lg),
            child: Text(switch (settings.typingStrictness) {
              TypingStrictness.strict =>
                'ae/oe/ue/ss and typos count as wrong.',
              TypingStrictness.normal =>
                'A one-letter typo in a longer word, or ae for ä, counts '
                    'as “almost”. Articles and endings are always strict.',
              TypingStrictness.lenient =>
                'Also allows two typos in words of 8+ letters. Articles '
                    'and endings are always strict.',
            }, style: tt.bodySmall?.copyWith(color: t.inkMuted)),
          ),
          const _Header('Speech'),
          if (speech.bundledAvailable) ...[
            ListTile(
              title: const Text(S.voiceSourceTitle),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: StufeTokens.sm),
                child: SegmentedButton<SpeechSource>(
                  segments: const [
                    ButtonSegment(
                      value: SpeechSource.phone,
                      label: Text(S.voiceSourcePhone),
                      icon: Icon(Icons.phone_android_outlined),
                    ),
                    ButtonSegment(
                      value: SpeechSource.bundled,
                      label: Text(S.voiceSourceBundled),
                      icon: Icon(Icons.record_voice_over_outlined),
                    ),
                  ],
                  selected: {settings.speechSource},
                  onSelectionChanged: (v) async {
                    // Preview in the new voice once speech has the change.
                    await cubit.update(
                      (s) => s.copyWith(speechSource: v.first),
                    );
                    if (context.mounted) {
                      await context.read<SpeechAvailabilityCubit>().speak(
                        'Guten Tag!',
                      );
                    }
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: StufeTokens.lg),
              child: Text(
                settings.speechSource == SpeechSource.bundled
                    ? S.voiceSourceBundledHint
                    : S.voiceSourcePhoneHint,
                style: tt.bodySmall?.copyWith(color: t.inkMuted),
              ),
            ),
          ],
          if (!speech.germanTts)
            const ListTile(
              leading: Icon(Icons.volume_off_outlined),
              title: Text(S.ttsMissingTitle),
              subtitle: Text(S.ttsMissingBody),
            ),
          if (speech.tts.voices.isNotEmpty)
            ListTile(
              title: Text(
                speech.usesBundled ? S.phoneVoiceForOwnCards : 'German voice',
              ),
              subtitle: Text(settings.voiceName ?? 'System default'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickVoice(context),
            ),
          _SliderTile(
            title: 'Normal speed',
            value: settings.normalRate,
            min: 0.2,
            max: 0.8,
            divisions: 12,
            label: settings.normalRate.toStringAsFixed(2),
            onChanged: (v) => set(
              (s) => s.copyWith(normalRate: double.parse(v.toStringAsFixed(2))),
            ),
            onChangeEnd: (_) =>
                context.read<SpeechAvailabilityCubit>().speak('Guten Tag!'),
          ),
          _SliderTile(
            title: 'Slow speed',
            value: settings.slowRate,
            min: 0.1,
            max: 0.6,
            divisions: 10,
            label: settings.slowRate.toStringAsFixed(2),
            onChanged: (v) => set(
              (s) => s.copyWith(slowRate: double.parse(v.toStringAsFixed(2))),
            ),
          ),
          SwitchListTile(
            title: const Text('Auto-play audio on reveal'),
            value: settings.autoPlay,
            onChanged: (v) => set((s) => s.copyWith(autoPlay: v)),
          ),
          SwitchListTile(
            title: const Text(S.answerSoundsTitle),
            subtitle: const Text(S.answerSoundsSub),
            value: settings.answerSounds,
            onChanged: (v) => set((s) => s.copyWith(answerSounds: v)),
          ),
          SwitchListTile(
            title: const Text('Vary voices in listening drills'),
            subtitle: Text(
              speech.usesBundled
                  ? '${speech.voiceCount} Stufe voices in minimal pairs'
                  : speech.tts.voices.length > 1
                  ? '${speech.tts.voices.length} German voices installed'
                  : 'Install more German voices for better training',
            ),
            value: settings.varyVoices,
            onChanged: (v) => set((s) => s.copyWith(varyVoices: v)),
          ),
          SwitchListTile(
            key: speakingKey,
            title: const Text('Speaking exercises'),
            subtitle: Text(recognizerHint),
            value: settings.speakingEnabled && speech.speakingPossible,
            onChanged: speech.speakingPossible || micDenied
                ? (v) {
                    if (micDenied) {
                      context.read<SpeechAvailabilityCubit>().retryRecognizer();
                    }
                    set((s) => s.copyWith(speakingEnabled: v));
                  }
                : null,
          ),
          const _Header('Display'),
          SwitchListTile(
            title: const Text('Gender colours'),
            subtitle: const Text('The der/die/das badges always stay.'),
            secondary: const GenderBadge(gender: Gender.feminine),
            value: settings.genderColours,
            onChanged: (v) => set((s) => s.copyWith(genderColours: v)),
          ),
          ListTile(
            title: const Text('Theme'),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: StufeTokens.sm),
              child: SegmentedButton<AppThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: AppThemeMode.system,
                    label: Text('System'),
                  ),
                  ButtonSegment(
                    value: AppThemeMode.light,
                    label: Text('Light'),
                  ),
                  ButtonSegment(value: AppThemeMode.dark, label: Text('Dark')),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (v) =>
                    set((s) => s.copyWith(themeMode: v.first)),
              ),
            ),
          ),
          const _Header('Reminder'),
          const ReminderTiles(),
          const _Header('Your data'),
          const BackupSection(),
          const _Header('About'),
          ListTile(
            title: const Text('About Stufe & privacy'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Routes.about),
          ),
          ListTile(
            title: const Text(S.licences),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showLicences(context),
          ),
          if (kDebugMode) ...[
            const _Header('Debug'),
            ListTile(
              title: const Text('Content counts'),
              onTap: () => context.push(Routes.debugContent),
            ),
            ListTile(
              title: const Text('Glyph test'),
              onTap: () => context.push(Routes.debugGlyphs),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _pickVoice(BuildContext context) async {
    final speech = context.read<SpeechAvailabilityCubit>();
    final cubit = context.read<SettingsCubit>();
    final voices = speech.state.tts.voices;
    final chosen = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            title: const Text('System default'),
            onTap: () => Navigator.pop(context, ''),
          ),
          for (final v in voices)
            ListTile(
              title: Text(v.name),
              subtitle: Text(v.locale),
              selected: v.name == cubit.state.voiceName,
              onTap: () => Navigator.pop(context, v.name),
            ),
        ],
      ),
    );
    if (chosen == null) {
      return;
    }
    final voice = voices.where((v) => v.name == chosen).firstOrNull;
    await cubit.update(
      (s) => s.copyWith(
        voiceName: () => voice?.name,
        voiceLocale: () => voice?.locale,
      ),
    );
    await speech.speak('Guten Tag!');
  }
}

class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.label,
    required this.onChanged,
    this.subtitle,
    this.onChangeEnd,
  });

  final String title;
  final String? subtitle;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String label;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        StufeTokens.lg,
        StufeTokens.sm,
        StufeTokens.lg,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: tt.titleSmall)),
              Text(label, textAlign: TextAlign.end, style: tt.titleSmall),
            ],
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: tt.bodySmall?.copyWith(color: context.tokens.inkMuted),
            ),
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            label: label,
            semanticFormatterCallback: (_) => '$title $label',
            onChanged: (v) {
              // A tick you can feel at each step, like a detent.
              if (v != value) {
                unawaited(HapticFeedback.selectionClick());
              }
              onChanged(v);
            },
            onChangeEnd: onChangeEnd,
          ),
        ],
      ),
    );
  }
}

/// The bundle already holds the root LICENSE (the GPL), listed as "stufe".
void _showLicences(BuildContext context) => showLicensePage(
  context: context,
  applicationName: S.appName,
  applicationLegalese: S.copyright,
);

/// About and privacy (§7.2: be honest about the system recogniser).
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('About Stufe')),
      body: ListView(
        padding: const EdgeInsets.all(StufeTokens.lg).withBottomInset(context),
        children: [
          Text('Stufe', style: tt.headlineMedium),
          Text(S.subtitle, style: tt.titleMedium),
          const SizedBox(height: StufeTokens.sm),
          const Text(
            'die Stufe = step, level. An offline German course with spaced '
            'repetition (FSRS) and short, targeted exercises.',
          ),
          const SizedBox(height: StufeTokens.xl),
          Text('Privacy', style: tt.titleLarge),
          const SizedBox(height: StufeTokens.sm),
          const Text(
            '• No accounts, no ads, no analytics. Stufe has no internet '
            'permission in its release build.\n'
            '• Your progress stays on this device. Backups are files you '
            'save or share yourself.\n'
            '• Audio uses your phone\'s own text-to-speech engine, or, if '
            'you choose “Stufe voices”, recordings built into the app.\n'
            '• Speaking steps use your phone\'s speech recogniser. Stufe asks '
            'for on-device recognition and sends nothing anywhere itself. If '
            'no offline German model is installed, the system recogniser may '
            'use an online service. You can turn speaking off in Settings.',
          ),
          const SizedBox(height: StufeTokens.xl),
          Text(S.licence, style: tt.titleLarge),
          const SizedBox(height: StufeTokens.sm),
          const Text(S.copyright),
          const Text(S.licenceNotice),
          const SizedBox(height: StufeTokens.sm),
          const Text(S.sourceCode),
          // Selectable, not a link: the release build has no INTERNET.
          const SelectableText(S.sourceUrl),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => _showLicences(context),
              child: const Text(S.licences),
            ),
          ),
          const SizedBox(height: StufeTokens.xl),
          Text('Fonts', style: tt.titleLarge),
          const Text(
            'Source Serif 4 and Stufe Sans (from Source Sans 3), both under the SIL Open Font License.',
          ),
        ],
      ),
    );
  }
}

/// Debug: item counts per topic and kind (M1 acceptance).
class ContentStatsPage extends StatelessWidget {
  const ContentStatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.read<CurriculumStore>().current;
    final tt = Theme.of(context).textTheme;
    String kindOf(ContentItem i) =>
        '${i.runtimeType}${i.isTransferOnly ? ' (transfer)' : ''}';
    final byKind = <String, int>{};
    for (final i in c.items) {
      byKind[kindOf(i)] = (byKind[kindOf(i)] ?? 0) + 1;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Content counts')),
      body: ListView(
        padding: const EdgeInsets.all(StufeTokens.lg).withBottomInset(context),
        children: [
          Text('Version ${c.contentVersion}', style: tt.titleMedium),
          const SizedBox(height: StufeTokens.md),
          Text('By kind', style: tt.titleLarge),
          for (final e in byKind.entries) Text('${e.key}: ${e.value}'),
          Text(
            'Sentences: ${c.sentences.where((s) => !s.clozeOnly).length}'
            ' (+${c.sentences.where((s) => s.clozeOnly).length} cloze-only)',
          ),
          Text('Error bank: ${c.errors.length}'),
          Text('Pronoun swaps: ${c.pronounSwaps.length}'),
          Text('Situations: ${c.situations.length}'),
          Text('Guides: ${c.guides.length}'),
          const SizedBox(height: StufeTokens.lg),
          Text('By topic', style: tt.titleLarge),
          for (final t in c.topics)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                '${t.id}: ${c.itemsInTopic(t.id).length} items — '
                '${{for (final i in c.itemsInTopic(t.id)) kindOf(i)}.map((k) => '$k ${c.itemsInTopic(t.id).where((i) => kindOf(i) == k).length}').join(', ')}',
              ),
            ),
        ],
      ),
    );
  }
}

/// Debug: every German letter and IPA symbol must render (§10).
class GlyphTestPage extends StatelessWidget {
  const GlyphTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.read<CurriculumStore>().current;
    final ipa = {
      for (final r in c.itemsOfType<SoundRule>()) r.ipa,
      for (final l in c.itemsOfType<Letter>()) l.ipa,
    }.join('  ');
    const letters = 'ä ö ü ß Ä Ö Ü ẞ';
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Glyph test')),
      body: ListView(
        padding: const EdgeInsets.all(StufeTokens.lg).withBottomInset(context),
        children: [
          // A font specimen: it names families and sizes on purpose, so it
          // is the one place `fontFamily` and `fontSize` literals stay.
          Text('Stufe Sans', style: tt.titleMedium),
          const Text(
            letters,
            style: TextStyle(fontFamily: StufeFonts.sans, fontSize: 28),
          ),
          Text(
            ipa,
            style: const TextStyle(fontFamily: StufeFonts.sans, fontSize: 22),
          ),
          const SizedBox(height: StufeTokens.lg),
          Text('Source Serif 4 (text)', style: tt.titleMedium),
          const Text(
            letters,
            style: TextStyle(fontFamily: StufeFonts.serifText, fontSize: 24),
          ),
          const Text(
            'Übung Schöne Größe',
            style: TextStyle(fontFamily: StufeFonts.serifText, fontSize: 18),
          ),
          const SizedBox(height: StufeTokens.lg),
          Text('Source Serif 4 (display)', style: tt.titleMedium),
          const Text(
            letters,
            style: TextStyle(fontFamily: StufeFonts.serifDisplay, fontSize: 28),
          ),
          const Text(
            'Übung Schöne Größe',
            style: TextStyle(fontFamily: StufeFonts.serifDisplay, fontSize: 28),
          ),
          const SizedBox(height: StufeTokens.lg),
          Text('Small caps (smcp, c2sc)', style: tt.titleMedium),
          const Text(
            'Stufe Sans Study Speech 2026',
            key: Key('glyph-small-caps'),
            style: TextStyle(
              fontFamily: StufeFonts.sans,
              fontSize: 20,
              fontFeatures: smallCaps,
            ),
          ),
          const SizedBox(height: StufeTokens.lg),
          Text('Tabular figures (tnum, serif)', style: tt.titleMedium),
          const Text(
            '1111\n8888',
            key: Key('glyph-tabular'),
            style: TextStyle(
              fontFamily: StufeFonts.serifText,
              fontSize: 20,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Daily reminder: off by default; asks for the notification permission
/// only when switched on (§3.6).
class ReminderTiles extends StatelessWidget {
  const ReminderTiles({super.key});

  static String formatMinutes(BuildContext context, int minutes) =>
      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);

  /// Turns the reminder on (asking for the notification permission) or
  /// off. Also used by Today's one-time offer.
  static Future<void> setEnabled(BuildContext context, bool on) async {
    final cubit = context.read<SettingsCubit>();
    if (!on) {
      await cubit.update((s) => s.copyWith(reminderEnabled: false));
      return;
    }
    final granted = await context.read<ReminderScheduler>().requestPermission();
    if (!granted) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Notifications are turned off for Stufe. You can allow them '
              'in Android settings.',
            ),
          ),
        );
      }
      return;
    }
    await cubit.update((s) => s.copyWith(reminderEnabled: true));
  }

  Future<void> _pickTime(BuildContext context) async {
    final cubit = context.read<SettingsCubit>();
    final m = cubit.state.reminderMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60),
    );
    if (picked != null) {
      await cubit.update(
        (s) => s.copyWith(reminderMinutes: picked.hour * 60 + picked.minute),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    return Column(
      children: [
        SwitchListTile(
          title: const Text('Daily reminder'),
          subtitle: const Text(S.reminderSubtitle),
          value: settings.reminderEnabled,
          onChanged: (v) => setEnabled(context, v),
        ),
        ListTile(
          title: const Text('Reminder time'),
          enabled: settings.reminderEnabled,
          trailing: Text(
            formatMinutes(context, settings.reminderMinutes),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          onTap: () => _pickTime(context),
        ),
      ],
    );
  }
}
