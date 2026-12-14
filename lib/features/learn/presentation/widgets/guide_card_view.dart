// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stufe/core/text/text_helpers.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/theme/stufe_type.dart';
import 'package:stufe/core/widgets/gender_badge.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/guide.dart';
import 'package:stufe/features/content/presentation/widgets/verb_form_text.dart';
import 'package:stufe/features/practice/domain/entities/exercise_type.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';
import 'package:stufe/features/speech/presentation/widgets/speaker_button.dart';

/// One guide card (§3.2): try-first question, text, table, reference list,
/// verb tables or the closing "What you'll practise".
class GuideCardView extends StatelessWidget {
  const GuideCardView({
    required this.card,
    required this.curriculum,
    this.scrollable = true,
    super.key,
  });

  final GuideCard card;
  final Curriculum curriculum;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final child = switch (card) {
      final TryFirstCard c => _TryFirstView(card: c),
      final TextCard c => _TextCardView(card: c),
      final TableCard c => _TableCardView(card: c),
      final ReferenceCard c => _ReferenceView(card: c, curriculum: curriculum),
      final VerbTableCard c => _VerbTablesView(card: c, curriculum: curriculum),
      final PractiseCard c => _PractiseView(card: c),
    };
    if (!scrollable) {
      return child;
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(StufeTokens.lg),
      child: child,
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: StufeTokens.md),
    child: Text(
      balanceTail(text),
      style: Theme.of(context).textTheme.headlineSmall,
      semanticsLabel: text,
    ),
  );
}

class _ExampleRow extends StatelessWidget {
  const _ExampleRow(this.de, this.en);
  final String de;
  final String en;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SpeakerButton(de, size: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GermanText(de, role: GermanRole.body),
                Text(
                  en,
                  style: tt.bodyMedium?.copyWith(
                    color: context.tokens.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TryFirstView extends StatefulWidget {
  const _TryFirstView({required this.card});
  final TryFirstCard card;

  @override
  State<_TryFirstView> createState() => _TryFirstViewState();
}

class _TryFirstViewState extends State<_TryFirstView> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final c = widget.card;
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Try first', style: tt.labelSmall),
        const SizedBox(height: StufeTokens.sm),
        Text(c.prompt, style: tt.titleLarge),
        if (c.audio != null)
          Align(
            alignment: Alignment.centerLeft,
            child: SpeakerButton(c.audio!, size: 36, label: 'Play'),
          ),
        const SizedBox(height: StufeTokens.md),
        for (var i = 0; i < c.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: StufeTokens.sm),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.all(StufeTokens.md),
                side: BorderSide(
                  width: 1.5,
                  color: _picked == null
                      ? t.rule
                      : i == c.answer
                      ? t.correct
                      : i == _picked
                      ? t.wrong
                      : t.rule,
                ),
              ),
              onPressed: _picked != null
                  ? null
                  : () {
                      setState(() => _picked = i);
                      if (c.revealAudio != null) {
                        context.read<SpeechAvailabilityCubit>().speak(
                          c.revealAudio!,
                        );
                      }
                    },
              child: GermanText(c.options[i], role: GermanRole.lemma),
            ),
          ),
        if (_picked != null) ...[
          const SizedBox(height: StufeTokens.sm),
          Text(
            _picked == c.answer ? 'Yes!' : 'Good guess, but:',
            style: tt.titleMedium?.copyWith(
              color: _picked == c.answer ? t.correct : t.almost,
            ),
          ),
          const SizedBox(height: 4),
          MarkupText(c.explanation, style: tt.bodyLarge),
        ] else
          Text(
            'Guess first: a wrong guess still helps you remember.',
            style: tt.bodySmall?.copyWith(color: t.inkMuted),
          ),
      ],
    );
  }
}

class _TextCardView extends StatelessWidget {
  const _TextCardView({required this.card});
  final TextCard card;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Title(card.title),
        MarkupText(card.body, style: tt.bodyLarge),
        if (card.examples.isNotEmpty) const SizedBox(height: StufeTokens.md),
        for (final e in card.examples) _ExampleRow(e.de, e.en),
      ],
    );
  }
}

class _TableCardView extends StatelessWidget {
  const _TableCardView({required this.card});
  final TableCard card;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    final speech = context.read<SpeechAvailabilityCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Title(card.title),
        Table(
          border: TableBorder(horizontalInside: BorderSide(color: t.rule)),
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              children: [
                for (final h in card.columns)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      h,
                      style: tt.labelMedium?.copyWith(color: t.inkMuted),
                    ),
                  ),
              ],
            ),
            for (final row in card.rows)
              TableRow(
                children: [
                  for (final (i, cell) in row.indexed)
                    card.audioColumns.contains(i) && cell.isNotEmpty
                        ? InkWell(
                            onTap: () => speech.speak(cell),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 2,
                              ),
                              child: GermanText(cell, role: GermanRole.body),
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 2,
                            ),
                            child: Text(cell, style: tt.bodyMedium),
                          ),
                ],
              ),
          ],
        ),
        if (card.note != null) ...[
          const SizedBox(height: StufeTokens.md),
          MarkupText(card.note!, style: tt.bodyMedium),
        ],
        if (card.audioColumns.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: StufeTokens.sm),
            child: Text(
              'Tap a German word to hear it.',
              style: tt.bodySmall?.copyWith(color: t.inkMuted),
            ),
          ),
      ],
    );
  }
}

class _ReferenceView extends StatelessWidget {
  const _ReferenceView({required this.card, required this.curriculum});
  final ReferenceCard card;
  final Curriculum curriculum;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    final speech = context.read<SpeechAvailabilityCubit>();
    final ipaStyle = context.stufeText.ipa;
    final rows = <Widget>[];
    switch (card.kind) {
      case ReferenceKind.letters:
        for (final l in curriculum.itemsOfType<Letter>()) {
          rows.add(
            ListTile(
              dense: true,
              onTap: () => speech.speak(l.spokenName),
              leading: SizedBox(
                width: 48,
                child: GermanText(l.glyph, role: GermanRole.word),
              ),
              title: GermanText(l.spokenName, role: GermanRole.lemma),
              subtitle: Text('[${l.ipa}]  ${l.hint}', style: ipaStyle),
              trailing: const Icon(Icons.volume_up_outlined, size: 20),
            ),
          );
        }
      case ReferenceKind.soundRules:
        for (final r in curriculum.itemsOfType<SoundRule>()) {
          rows.add(
            ListTile(
              dense: true,
              title: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: r.spelling,
                      style: context.stufeText.lemma,
                      locale: const Locale('de'),
                    ),
                    TextSpan(text: '  [${r.ipa}]', style: ipaStyle),
                  ],
                ),
              ),
              subtitle: Wrap(
                spacing: 8,
                children: [
                  Text(r.hint, style: tt.bodySmall),
                  for (final ex in r.examples)
                    InkWell(
                      onTap: () => speech.speak(ex.text),
                      child: Text.rich(
                        TextSpan(
                          locale: GermanText.german,
                          children: [
                            TextSpan(text: ex.before),
                            TextSpan(
                              text: ex.highlight,
                              style: TextStyle(
                                color: t.ending,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextSpan(text: ex.after),
                          ],
                        ),
                        locale: const Locale('de'),
                        style: context.stufeText.small,
                      ),
                    ),
                ],
              ),
            ),
          );
        }
      case ReferenceKind.genderRules:
        for (final r in curriculum.itemsOfType<GenderRule>()) {
          if (card.gender != null && r.gender != card.gender) {
            continue;
          }
          final examples = r.exampleNounIds
              .map(curriculum.itemOf<Noun>)
              .whereType<Noun>()
              .where((n) => !n.isTransferOnly)
              .take(4);
          final exceptions = r.exceptionNounIds
              .map(curriculum.itemOf<Noun>)
              .whereType<Noun>();
          rows.add(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (r.gender != null)
                        GenderBadge(
                          gender: r.gender,
                          size: GenderBadgeSize.small,
                        ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(r.english, style: tt.titleSmall)),
                    ],
                  ),
                  Text(r.reliability.label, style: tt.labelSmall),
                  if (examples.isNotEmpty)
                    GermanText(
                      examples.map((n) => n.withArticle).join(', '),
                      role: GermanRole.small,
                    ),
                  if (exceptions.isNotEmpty)
                    Wrap(
                      spacing: StufeTokens.xs,
                      children: [
                        Text(
                          'Exceptions:',
                          style: tt.bodyMedium?.copyWith(color: t.almost),
                        ),
                        GermanText(
                          exceptions.map((n) => n.withArticle).join(', '),
                          role: GermanRole.small,
                          style: TextStyle(color: t.almost),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          );
        }
      case ReferenceKind.verbList:
        for (final id in card.ids) {
          final v = curriculum.itemOf<Verb>(id);
          if (v == null) {
            continue;
          }
          rows.add(
            ListTile(
              dense: true,
              onTap: () => speech.speak(v.infinitive),
              title: GermanText(v.infinitive, role: GermanRole.lemma),
              subtitle: Text(v.english),
              trailing: const Icon(Icons.volume_up_outlined, size: 20),
            ),
          );
        }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Title(card.title),
        if (card.body != null) ...[
          MarkupText(card.body!, style: tt.bodyLarge),
          const SizedBox(height: StufeTokens.sm),
        ],
        ...rows,
      ],
    );
  }
}

class _VerbTablesView extends StatelessWidget {
  const _VerbTablesView({required this.card, required this.curriculum});
  final VerbTableCard card;
  final Curriculum curriculum;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final speech = context.read<SpeechAvailabilityCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Title(card.title),
        if (card.body != null) ...[
          MarkupText(card.body!, style: tt.bodyLarge),
          const SizedBox(height: StufeTokens.md),
        ],
        Wrap(
          spacing: StufeTokens.xl,
          runSpacing: StufeTokens.lg,
          children: [
            for (final id in card.verbIds)
              if (curriculum.itemOf<Verb>(id) case final Verb v)
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 200,
                    maxWidth: 320,
                  ),
                  child: ConjugationTable(verb: v, onSpeak: speech.speak),
                ),
          ],
        ),
        if (card.note != null) ...[
          const SizedBox(height: StufeTokens.md),
          MarkupText(card.note!, style: tt.bodyMedium),
        ],
      ],
    );
  }
}

class _PractiseView extends StatelessWidget {
  const _PractiseView({required this.card});
  final PractiseCard card;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Title('What you’ll practise'),
        for (final code in card.exerciseCodes)
          ListTile(
            dense: true,
            leading: const Icon(Icons.check_circle_outline),
            title: Text(ExerciseType.describe(code), style: tt.titleMedium),
          ),
      ],
    );
  }
}
