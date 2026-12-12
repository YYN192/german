// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:stufe/app/routes.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/text/text_helpers.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/theme/stufe_type.dart';
import 'package:stufe/core/widgets/gender_badge.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/core/widgets/system_insets.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/presentation/widgets/verb_form_text.dart';
import 'package:stufe/features/library/presentation/cubit/word_detail_cubit.dart';
import 'package:stufe/features/practice/domain/services/feedback_factory.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';
import 'package:stufe/features/speech/presentation/widgets/speaker_button.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';
import 'package:stufe/features/srs/domain/services/spaced_repetition_scheduler.dart';

/// One word (§3.4): everything about it, the memory hook, and its cards.
class WordDetailPage extends StatelessWidget {
  const WordDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WordDetailCubit, WordDetailState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: GermanText(switch (state) {
            WordDetailReady(:final item) => item.display,
            _ => '',
          }, style: Theme.of(context).textTheme.titleLarge),
          actions: [
            if (state case WordDetailReady(:final item) when _isOwn(item)) ...[
              IconButton(
                tooltip: 'Edit my card',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () async {
                  final cubit = context.read<WordDetailCubit>();
                  await context.push(Routes.editCard(item.id));
                  await cubit.load();
                },
              ),
              IconButton(
                tooltip: 'Delete my card',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, item),
              ),
            ],
          ],
        ),
        body: switch (state) {
          WordDetailLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          WordDetailMissing() => const Center(
            child: Text('This entry is not in the course any more.'),
          ),
          final WordDetailReady s => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: StufeTokens.readingMaxWidth,
              ),
              child: ListView(
                padding: const EdgeInsets.all(StufeTokens.lg)
                    .withBottomInset(context),
                children: [
                  _Header(item: s.item),
                  const SizedBox(height: StufeTokens.lg),
                  _Facts(item: s.item),
                  const SizedBox(height: StufeTokens.lg),
                  _MnemonicEditor(initial: s.mnemonic, saved: s.saved),
                  const SizedBox(height: StufeTokens.xl),
                  _CardStats(cards: s.cards, now: s.now),
                ],
              ),
            ),
          ),
        },
      ),
    );
  }
}

bool _isOwn(ContentItem item) => switch (item) {
  Noun(:final userMade) => userMade,
  FreeCard() => true,
  _ => false,
};

Future<void> _confirmDelete(BuildContext context, ContentItem item) async {
  final cubit = context.read<WordDetailCubit>();
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      // The German word is set in the serif, the rest of the title in sans.
      title: Text.rich(
        TextSpan(
          children: [
            const TextSpan(text: 'Delete '),
            TextSpan(
              text: item.display,
              style: GermanText.resolve(context, role: GermanRole.lemma),
            ),
            const TextSpan(text: '?'),
          ],
        ),
      ),
      content: const Text(
        'The card leaves your sessions. Your past answers stay in the '
        'statistics.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if ((ok ?? false) && await cubit.deleteUserCard() && context.mounted) {
    context.pop();
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.item});
  final ContentItem item;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: StufeTokens.md,
          children: [
            if (item case Noun(:final gender, :final isPluralOnly))
              GenderBadge(
                gender: gender,
                plural: isPluralOnly,
                size: GenderBadgeSize.large,
              ),
            // The badge already says the article (once is enough).
            GermanText(switch (item) {
              Noun(:final lemma) => lemma,
              _ => item.display,
            }, role: GermanRole.headword),
            if (item.hasGermanSpeech) ...[
              SpeakerButton(item.spoken),
              SpeakerButton(item.spoken, slow: true, label: 'Play slowly'),
            ],
          ],
        ),
        if (item case Letter(:final ipa))
          Text('[$ipa]', style: context.stufeText.ipa),
        const SizedBox(height: StufeTokens.xs),
        Text(
          item.allEnglish.join(', '),
          style: tt.bodyLarge?.copyWith(color: t.inkMuted),
        ),
      ],
    );
  }
}

/// A fact. A label is a last resort: pass one only where a reader scans
/// for it; it is then a quiet eyebrow above the value.
class _Line extends StatelessWidget {
  const _Line(this.child, {this.label});
  final String? label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: StufeTokens.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label case final l?) ...[
          Text(l, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: StufeTokens.xs),
        ],
        child,
      ],
    ),
  );
}

class _Facts extends StatelessWidget {
  const _Facts({required this.item});
  final ContentItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.read<CurriculumStore>().current;
    final fb = FeedbackFactory(c);
    final example = fb.exampleFor(item);
    final tt = Theme.of(context).textTheme;
    final muted = tt.bodyMedium?.copyWith(color: context.tokens.inkMuted);
    final topics = [
      for (final id in item.topicIds)
        if (c.topic(id) case final t?) t.title,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (item case final Noun n) ...[
          _Line(
            n.isPluralOnly
                ? Text('Plural only (always die)', style: muted)
                : n.plural == null
                ? Text('No plural', style: muted)
                : Wrap(
                    spacing: StufeTokens.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      GermanText(
                        'die ${n.allPlurals.join(' / die ')}',
                        role: GermanRole.lemma,
                      ),
                      Chip(
                        label: Text(n.pluralPattern.chip),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
          ),
          if (fb.genderReason(n) case final why?) _Line(Text(why)),
        ],
        if (item case final Verb v) ...[
          _Line(Text(v.group.rule)),
          if (v.principalParts case final p?)
            _Line(
              label: 'Past',
              GermanText(
                '${p.praeteritum} · ${p.auxiliary} ${p.partizip2}',
                role: GermanRole.lemma,
              ),
            ),
        ],
        if (example != null)
          _Line(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GermanText(example.de, role: GermanRole.body),
                      Text(example.en, style: muted),
                    ],
                  ),
                ),
                SpeakerButton(example.de, size: 20),
              ],
            ),
          ),
        if (switch (item) {
              Noun(:final notes) || Verb(:final notes) => notes,
              GenderRule(:final note) || Chunk(:final note) => note,
              _ => null,
            }
            case final note?)
          _Line(MarkupText(note, style: tt.bodyMedium)),
        if (topics.isNotEmpty)
          _Line(
            Text(
              topics.join(', '),
              style: tt.bodySmall?.copyWith(color: context.tokens.inkMuted),
            ),
          ),
        if (item case final Verb v when !v.meaningOnly) ...[
          const SizedBox(height: StufeTokens.sm),
          ConjugationTable(
            verb: v,
            onSpeak: (text) =>
                context.read<SpeechAvailabilityCubit>().speak(text),
          ),
        ],
      ],
    );
  }
}

class _MnemonicEditor extends StatefulWidget {
  const _MnemonicEditor({required this.initial, required this.saved});
  final String initial;
  final bool saved;

  @override
  State<_MnemonicEditor> createState() => _MnemonicEditorState();
}

class _MnemonicEditorState extends State<_MnemonicEditor> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _changed => _controller.text.trim() != widget.initial;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          minLines: 1,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Your memory hook',
            hintText: 'An image or a story that links the word to its gender',
            prefixIcon: Icon(Icons.lightbulb_outline),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: StufeTokens.sm),
        Row(
          children: [
            if (widget.saved && !_changed)
              Text(
                'Saved.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: context.tokens.correct),
              ),
            const Spacer(),
            FilledButton.tonal(
              onPressed: _changed
                  ? () => context.read<WordDetailCubit>().saveMnemonic(
                      _controller.text,
                    )
                  : null,
              child: const Text('Save hook'),
            ),
          ],
        ),
      ],
    );
  }
}

class _CardStats extends StatelessWidget {
  const _CardStats({required this.cards, required this.now});
  final List<StudyCard> cards;
  final DateTime now;

  static String stateLabel(StudyCard c) => switch (c.state) {
    CardState.learning => c.reps == 0 ? 'New' : 'Learning',
    CardState.review => c.isMastered ? 'Mastered' : 'Review',
    CardState.relearning => 'Relearning',
  };

  static String dueText(StudyCard c, DateTime now) {
    if (!c.due.isAfter(now)) {
      return 'due now';
    }
    final d = c.due.difference(now);
    return d.inDays >= 7
        ? 'due ${DateFormat.yMMMd().format(c.due.toLocal())}'
        : 'due in ${formatInterval(d)}';
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Your cards', style: tt.titleMedium),
        const SizedBox(height: StufeTokens.xs),
        if (cards.isEmpty)
          Text(
            'Not studied yet. It comes up in its topic in Learn.',
            style: tt.bodyMedium?.copyWith(color: t.inkMuted),
          )
        else
          for (final c in cards)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(c.facet.label),
              subtitle: Text(
                nb(
                  [
                    stateLabel(c),
                    if (!c.suspended) dueText(c, now),
                    if (c.stability != null)
                      'stability ${c.stabilityDays.toStringAsFixed(1)} d',
                    '${c.lapses} ${S.plural(c.lapses, 'lapse')}',
                  ].join(' · '),
                ),
              ),
              secondary: c.isLeech
                  ? Tooltip(
                      message: 'Leech',
                      child: Icon(Icons.warning_amber_rounded, color: t.almost),
                    )
                  : null,
              value: !c.suspended,
              onChanged: (active) =>
                  context.read<WordDetailCubit>().setPaused(c, paused: !active),
            ),
        if (cards.isNotEmpty)
          Text(
            'Switch a card off to pause it; it keeps its schedule.',
            style: tt.bodySmall?.copyWith(color: t.inkMuted),
          ),
      ],
    );
  }
}
