// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:stufe/app/routes.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/text/text_helpers.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/core/widgets/stat_chip.dart';
import 'package:stufe/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:stufe/features/progress/presentation/widgets/day_bar_chart.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// Progress (§3.5): the streak and XP (R10 as amended 2026-12-01), then
/// simple charts and lists.
class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<ProgressCubit, ProgressState>(
          builder: (context, state) => switch (state) {
            ProgressLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            ProgressFailed(:final message) => Center(child: Text(message)),
            final ProgressReady s => RefreshIndicator(
              onRefresh: () => context.read<ProgressCubit>().load(),
              child: _ProgressList(s),
            ),
          },
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children, this.note});
  final String title;
  final String? note;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: StufeTokens.md),
      // A merged card swallowed the topic rows' taps: TalkBack reads the
      // title, the note and each row on its own instead (#10).
      semanticContainer: false,
      child: Padding(
        padding: const EdgeInsets.all(StufeTokens.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(header: true, child: Text(title, style: tt.titleMedium)),
            if (note != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  nb(note!),
                  style: tt.bodySmall?.copyWith(color: context.tokens.inkMuted),
                ),
              ),
            const SizedBox(height: StufeTokens.md),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ProgressList extends StatelessWidget {
  const _ProgressList(this.s);
  final ProgressReady s;

  Widget _itemTile(BuildContext context, ItemStat i) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: GermanText(i.display, role: GermanRole.lemma),
    subtitle: Text(i.detail),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => context.push(Routes.word(i.itemId)),
  );

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    final retention = s.retention;
    final dueToday = s.forecast.first.count;
    final dueWeek = s.forecast.take(7).fold(0, (a, d) => a + d.count);
    return ListView(
      // Top 12 dp: the title sits where Learn's app-bar title does.
      padding: const EdgeInsets.fromLTRB(
        StufeTokens.lg,
        StufeTokens.md,
        StufeTokens.lg,
        StufeTokens.lg,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: StufeTokens.md),
          child: Semantics(
            header: true,
            child: Text(S.progress, style: tt.headlineMedium),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: StufeTokens.lg),
          child: Wrap(
            spacing: StufeTokens.sm,
            runSpacing: StufeTokens.sm,
            children: [
              StatChip(
                key: const Key('progress-streak'),
                icon: Icons.event_repeat_rounded,
                value: '${s.streak.current}',
                label: S.streakLabel,
                accent: s.streak.current > 0,
              ),
              StatChip(
                icon: Icons.emoji_events_outlined,
                value: '${s.streak.longest}',
                label: S.bestStreak,
              ),
              StatChip(
                key: const Key('progress-xp'),
                icon: Icons.bolt_rounded,
                value: NumberFormat.decimalPattern().format(s.xp),
                label: S.xpLabel,
                accent: s.xp > 0,
              ),
              StatChip(
                icon: Icons.verified_outlined,
                value: '${s.matureCards}',
                label: S.masteredLabel,
              ),
            ],
          ),
        ),
        _Section(
          title: 'Reviews per day',
          note: 'Last 30 days: ${s.reviewsLast30} answers',
          children: [
            if (s.reviewsLast30 == 0)
              Text(
                S.emptyChart,
                style: tt.bodyMedium?.copyWith(color: t.inkMuted),
              )
            else
              DayBarChart(
                days: s.reviewsPerDay,
                semanticLabel:
                    '${s.reviewsLast30} answers in the last 30 days, '
                    '${s.reviewsPerDay.last.count} today.',
              ),
          ],
        ),
        _Section(
          title: 'True retention',
          note:
              'Share of review answers you got right the first time '
              '(last 90 days). Target: '
              '${(s.desiredRetention * 100).round()}%.',
          children: [
            Text(
              retention.total == 0 ? '–' : '${(retention.rate * 100).round()}%',
              style: tt.headlineMedium,
            ),
            Text(
              retention.total == 0
                  ? 'Shows up once cards reach review.'
                  : nb(
                      '${retention.correct} of ${retention.total} '
                      '${S.plural(retention.total, 'answer')}',
                    ),
              style: tt.bodyMedium?.copyWith(color: t.inkMuted),
            ),
          ],
        ),
        _Section(
          title: 'Due in the next 14 days',
          note: '$dueToday today (incl. overdue) · $dueWeek this week',
          children: [
            DayBarChart(
              days: s.forecast,
              labelEvery: 3,
              highlightFirst: true,
              semanticLabel:
                  '$dueToday ${S.plural(dueToday, 'card')} due today, '
                  '$dueWeek in the next 7 days.',
            ),
          ],
        ),
        _Section(
          title: 'Mastery by topic',
          note:
              '${s.matureCards} of ${s.cards} '
              '${S.plural(s.cards, 'card is', 'cards are')} mastered '
              '(stable for a week or more).',
          children: [
            for (final m in s.mastery)
              Semantics(
                button: true,
                label: '${m.title}: ${(m.share * 100).round()}% mastered',
                // excludeSemantics drops the InkWell's tap: give it back.
                onTap: () => context.push(Routes.topic(m.topicId)),
                excludeSemantics: true,
                child: InkWell(
                  onTap: () => context.push(Routes.topic(m.topicId)),
                  // A 48 dp row: these were 29 dp, unseen by the tap-target
                  // check while the card merged them (#10).
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: StufeTokens.tapTarget,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: Text(m.title, style: tt.bodyMedium),
                        ),
                        Expanded(
                          flex: 4,
                          child: LinearProgressIndicator(
                            value: m.share,
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        SizedBox(
                          width: 44,
                          child: Text(
                            '${(m.share * 100).round()}%',
                            textAlign: TextAlign.end,
                            style: tt.labelMedium?.copyWith(color: t.inkMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        _Section(
          title: 'Slowest items',
          note:
              'Median answer time. Only for your information: time never '
              'lowers a grade.',
          children: [
            if (s.slowest.isEmpty)
              const Text('Not enough answers yet.')
            else
              for (final i in s.slowest) _itemTile(context, i),
          ],
        ),
        _Section(
          title: 'Leeches',
          note:
              'Cards forgotten $leechThreshold times or more. A memory hook '
              'helps.',
          children: [
            if (s.leeches.isEmpty)
              const Text('None. Nothing keeps slipping away.')
            else
              for (final i in s.leeches) _itemTile(context, i),
          ],
        ),
        if (s.speaking.attempts > 0)
          _Section(
            title: 'Speaking practice',
            note: 'Understood by the recogniser; not a pronunciation grade.',
            children: [
              Text(
                nb(
                  '${s.speaking.matched} of ${s.speaking.attempts} understood',
                ),
                style: tt.bodyLarge,
              ),
            ],
          ),
      ],
    );
  }
}
