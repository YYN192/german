// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:stufe/app/routes.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/text/text_helpers.dart';
import 'package:stufe/core/theme/motion.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/core/widgets/stat_chip.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/progress/domain/services/streak.dart';

/// The one-off "Make it stick" sheet for a new leech (§4.7).
class LeechSheet extends StatefulWidget {
  const LeechSheet({required this.prompt, required this.onDone, super.key});

  final LeechPrompt prompt;
  final void Function({String? mnemonic, bool suspend}) onDone;

  @override
  State<LeechSheet> createState() => _LeechSheetState();
}

class _LeechSheetState extends State<LeechSheet> {
  late final _note = TextEditingController(text: widget.prompt.mnemonic ?? '');

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.prompt;
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    return Padding(
      padding: EdgeInsets.only(
        left: StufeTokens.lg,
        right: StufeTokens.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + StufeTokens.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(S.makeItStick, style: tt.headlineSmall),
          const SizedBox(height: StufeTokens.sm),
          GermanText(p.display, role: GermanRole.lemma),
          const SizedBox(height: StufeTokens.sm),
          Text(S.leechBody, style: tt.bodyMedium),
          if (p.ruleText != null) ...[
            const SizedBox(height: StufeTokens.sm),
            MarkupText(
              p.ruleText!,
              style: tt.bodyMedium?.copyWith(color: t.inkMuted),
            ),
          ],
          if (p.relatedPair != null) ...[
            const SizedBox(height: StufeTokens.sm),
            GermanText('Listen for: ${p.relatedPair}', role: GermanRole.small),
          ],
          const SizedBox(height: StufeTokens.md),
          TextField(
            controller: _note,
            autofocus: true,
            maxLines: 2,
            decoration: const InputDecoration(labelText: S.mnemonic),
          ),
          const SizedBox(height: StufeTokens.md),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: StufeTokens.sm,
            children: [
              TextButton(
                onPressed: () =>
                    widget.onDone(mnemonic: _note.text, suspend: true),
                child: const Text(S.suspendForNow),
              ),
              TextButton(
                onPressed: () => widget.onDone(),
                child: const Text(S.skip),
              ),
              FilledButton(
                onPressed: () => widget.onDone(mnemonic: _note.text),
                child: const Text(S.saveHook),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String formatDuration(Duration d) {
  final m = d.inMinutes;
  final s = d.inSeconds % 60;
  return m == 0 ? '${s}s' : '${m}m ${s.toString().padLeft(2, '0')}s';
}

/// [formatDuration] as TalkBack should say it.
String spokenDuration(Duration d) =>
    S.durationSpoken(d.inMinutes, d.inSeconds % 60);

/// Past this, the summary suggests spreading practice over days instead
/// (Hooked, ch. 6: a habit-forming product should notice overuse).
const _longSession = Duration(minutes: 45);

/// At most two lines: the milestones reached, or else the streak day.
List<String> _milestoneLines(SessionSummary s) {
  final lines = [
    for (final m in s.milestones)
      switch (m) {
        TodayCounts() => S.todayCounts,
        StreakMilestone(:final days) => S.streakMilestone(days),
        NewBestStreak(:final days) => S.newBestStreak(days),
        XpMilestone(:final xp) => S.xpMilestone(
          NumberFormat.decimalPattern().format(xp),
        ),
      },
  ];
  if (lines.isEmpty) {
    if (s.streakDays case final n? when n > 0) {
      lines.add(n == 1 ? S.streakStarted : S.streakDay(n));
    }
  }
  return lines.take(2).toList();
}

/// End-of-session summary (§3.3). No confetti.
class SessionSummaryView extends StatelessWidget {
  const SessionSummaryView({
    required this.summary,
    required this.onDone,
    this.emptyReason,
    super.key,
  });

  final SessionSummary summary;
  final String? emptyReason;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    // One TalkBack stop per row: "Items done, 12", not two (#10).
    Widget stat(String label, String value, {String? spoken}) => MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: StufeTokens.sm),
        child: Row(
          children: [
            Expanded(child: Text(label, style: tt.bodyLarge)),
            Text(
              nb(value),
              textAlign: TextAlign.end,
              style: tt.titleLarge,
              semanticsLabel: spoken,
            ),
          ],
        ),
      ),
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(StufeTokens.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        // The summary arrives once, top to bottom: the end of a session is
        // the one place a little ceremony fits (DECISIONS: motion).
        children: _staggered(context, [
          Semantics(
            header: true,
            child: Text(S.summaryTitle, style: tt.headlineMedium),
          ),
          const SizedBox(height: StufeTokens.lg),
          if (emptyReason == null) ...[
            Wrap(
              spacing: StufeTokens.sm,
              runSpacing: StufeTokens.sm,
              children: [
                StatChip(
                  key: const Key('summary-xp'),
                  icon: Icons.bolt_rounded,
                  value: '+${summary.xpEarned}',
                  label: S.xpLabel,
                  accent: true,
                ),
                if (summary.streakDays case final n? when n > 0)
                  StatChip(
                    key: const Key('summary-streak'),
                    icon: Icons.event_repeat_rounded,
                    value: '$n',
                    label: S.streakLabel,
                    accent: true,
                  ),
              ],
            ),
            for (final line in _milestoneLines(summary))
              Padding(
                padding: const EdgeInsets.only(top: StufeTokens.sm),
                child: Text(
                  line,
                  style: tt.bodyLarge?.copyWith(color: t.inkMuted),
                ),
              ),
            if (summary.itemsDone > 0 && summary.elapsed >= _longSession)
              Padding(
                key: const Key('summary-long'),
                padding: const EdgeInsets.only(top: StufeTokens.sm),
                child: Text(S.plentyToday, style: tt.bodyMedium),
              ),
            const SizedBox(height: StufeTokens.lg),
          ],
          if (emptyReason != null) ...[
            Text(emptyReason!, style: tt.bodyLarge),
            const SizedBox(height: StufeTokens.lg),
          ] else ...[
            stat(S.itemsDone, '${summary.itemsDone}'),
            stat(
              S.accuracy,
              summary.firstAttempts == 0
                  ? '–'
                  : '${(summary.accuracy * 100).round()}%',
            ),
            stat(
              S.time,
              formatDuration(summary.elapsed),
              spoken: spokenDuration(summary.elapsed),
            ),
            if (summary.sprintMedianMs case final ms?)
              stat(
                'Article sprint: median time',
                nb('${(ms / 1000).toStringAsFixed(1)} s'),
              ),
            Divider(color: t.rule),
            if (summary.newLearned.isNotEmpty) ...[
              Text(S.newWords, style: tt.titleMedium),
              const SizedBox(height: 4),
              GermanText(summary.newLearned.join(' · '), role: GermanRole.body),
              const SizedBox(height: StufeTokens.md),
            ],
            if (summary.toWatch.isNotEmpty) ...[
              Text(S.toWatch, style: tt.labelSmall?.copyWith(color: t.almost)),
              Text(
                S.addHookHint,
                style: tt.bodySmall?.copyWith(color: t.inkMuted),
              ),
              Wrap(
                spacing: StufeTokens.xs,
                children: [
                  for (final w in summary.toWatch)
                    TextButton(
                      key: ValueKey('watch-${w.id}'),
                      onPressed: () => context.push(Routes.word(w.id)),
                      child: GermanText(
                        w.display,
                        role: GermanRole.body,
                        style: TextStyle(
                          color: t.almost,
                          decoration: TextDecoration.underline,
                          decorationColor: t.almost,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: StufeTokens.md),
            ],
          ],
          const SizedBox(height: StufeTokens.lg),
          FilledButton(onPressed: onDone, child: const Text(S.backToToday)),
        ]),
      ),
    );
  }

  static List<Widget> _staggered(BuildContext context, List<Widget> items) => [
    // Capped so the button never waits more than about half a second.
    for (final (i, w) in items.indexed) w.entrance(context, i < 10 ? i : 10),
  ];
}
