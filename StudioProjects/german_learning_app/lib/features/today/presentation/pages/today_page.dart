import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:stufe/app/routes.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';
import 'package:stufe/features/today/presentation/cubit/today_cubit.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  Future<void> _start(BuildContext context, String location) async {
    await context.push(location);
    if (context.mounted) {
      await context.read<TodayCubit>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(S.today),
        actions: [
          IconButton(
            tooltip: S.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(Routes.settings),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<TodayCubit>().load(),
        child: BlocBuilder<TodayCubit, TodayState>(
          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.all(StufeTokens.lg),
              children: [
                const _TtsBanner(),
                switch (state) {
                  TodayLoading() => const Padding(
                    padding: EdgeInsets.all(StufeTokens.xxl),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  TodayFailed(:final message) => Text(message),
                  final TodayReady s => _TodayContent(
                    state: s,
                    onStart: (loc) => _start(context, loc),
                  ),
                },
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TodayContent extends StatelessWidget {
  const _TodayContent({required this.state, required this.onStart});

  final TodayReady state;
  final void Function(String location) onStart;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    final s = state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(StufeTokens.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  s.nothingToDo ? S.allDone : S.startSession,
                  style: tt.headlineMedium,
                ),
                const SizedBox(height: StufeTokens.sm),
                Text(
                  S.todaySummary(
                    s.dueCount,
                    s.newAvailable,
                    s.estimatedMinutes,
                  ),
                  style: tt.bodyLarge?.copyWith(color: t.inkMuted),
                ),
                if (s.newCapReached)
                  Padding(
                    padding: const EdgeInsets.only(top: StufeTokens.xs),
                    child: Text(
                      "Today's new items are done. Change the limit in "
                      'Settings if you want more.',
                      style: tt.bodySmall?.copyWith(color: t.inkMuted),
                    ),
                  ),
                const SizedBox(height: StufeTokens.lg),
                FilledButton.icon(
                  onPressed: s.nothingToDo
                      ? null
                      : () => onStart(Routes.session()),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text(S.startSession),
                ),
                const SizedBox(height: StufeTokens.sm),
                OutlinedButton.icon(
                  onPressed: s.dueCount == 0
                      ? null
                      : () => onStart(
                          Routes.session(kind: 'quick', limit: s.quickLimit),
                        ),
                  icon: const Icon(Icons.bolt_outlined),
                  label: const Text(S.quick5),
                ),
              ],
            ),
          ),
        ),
        if (s.weakSpots.isNotEmpty) ...[
          const SizedBox(height: StufeTokens.xl),
          Text(S.weakSpots, style: tt.titleMedium),
          const SizedBox(height: StufeTokens.sm),
          Wrap(
            spacing: StufeTokens.sm,
            runSpacing: StufeTokens.sm,
            children: [
              for (final w in s.weakSpots)
                ActionChip(
                  label: GermanText(w.display),
                  avatar: Icon(Icons.priority_high, size: 16, color: t.almost),
                  tooltip: '${w.lapses} lapses',
                  onPressed: () => context.push(Routes.word(w.itemId)),
                ),
            ],
          ),
        ],
        const SizedBox(height: StufeTokens.xl),
        Text(S.studyCalendar, style: tt.titleMedium),
        const SizedBox(height: StufeTokens.sm),
        _StudyCalendar(days: s.calendar),
      ],
    );
  }
}

/// A quiet 14-day calendar of dots. No streak counter, no flame (R10).
class _StudyCalendar extends StatelessWidget {
  const _StudyCalendar({required this.days});
  final List<({DateTime day, int count})> days;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final studied = days.where((d) => d.count > 0).length;
    final fmt = DateFormat.E();
    return Semantics(
      label: 'Studied on $studied of the last 14 days',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final d in days)
            Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: d.count > 0 ? t.correct : Colors.transparent,
                    border: Border.all(
                      color: d.count > 0 ? t.correct : t.rule,
                      width: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  fmt.format(d.day).substring(0, 1),
                  style: TextStyle(fontSize: 11, color: t.inkMuted),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// "German voice not installed" (§3.1, §7.1), dismissible.
class _TtsBanner extends StatelessWidget {
  const _TtsBanner();

  @override
  Widget build(BuildContext context) {
    final show = context.select(
      (SpeechAvailabilityCubit c) => c.state.showTtsBanner,
    );
    final dismissed = context.select(
      (SettingsCubit c) => c.state.ttsBannerDismissed,
    );
    if (!show || dismissed) {
      return const SizedBox.shrink();
    }
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: StufeTokens.lg),
      child: Card(
        color: t.almostContainer,
        child: Padding(
          padding: const EdgeInsets.all(StufeTokens.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.volume_off_outlined, color: t.almost),
                  const SizedBox(width: StufeTokens.sm),
                  Expanded(
                    child: Text(S.ttsMissingTitle, style: tt.titleMedium),
                  ),
                ],
              ),
              const SizedBox(height: StufeTokens.sm),
              const MarkupText(S.ttsMissingBody),
              const SizedBox(height: StufeTokens.sm),
              Wrap(
                spacing: StufeTokens.sm,
                children: [
                  TextButton(
                    onPressed: () async {
                      final speech = context.read<SpeechAvailabilityCubit>();
                      final ok = await speech.openTtsSettings();
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Could not open the settings: follow the steps '
                              'above.',
                            ),
                          ),
                        );
                      }
                      unawaited(speech.check());
                    },
                    child: const Text(S.openTtsSettings),
                  ),
                  TextButton(
                    onPressed: () => context.read<SettingsCubit>().update(
                      (s) => s.copyWith(ttsBannerDismissed: true),
                    ),
                    child: const Text(S.dismiss),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
