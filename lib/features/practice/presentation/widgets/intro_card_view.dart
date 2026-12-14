// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';

import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/theme/stufe_type.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/presentation/widgets/verb_form_text.dart';
import 'package:stufe/features/practice/domain/services/feedback_factory.dart';
import 'package:stufe/features/practice/presentation/exercises/common.dart';

/// The introduction card of a new item (§4.3): the German with its badge,
/// plural, audio, English, an example and the rule tag, plus an optional
/// memory hook.
class IntroCardView extends StatefulWidget {
  const IntroCardView({
    required this.item,
    required this.curriculum,
    required this.onContinue,
    this.mnemonic,
    super.key,
  });

  final ContentItem item;
  final Curriculum curriculum;
  final String? mnemonic;
  final void Function(String? mnemonic) onContinue;

  @override
  State<IntroCardView> createState() => _IntroCardViewState();
}

class _IntroCardViewState extends State<IntroCardView> {
  late final _note = TextEditingController(text: widget.mnemonic ?? '');
  bool _editing = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    final fb = FeedbackFactory(widget.curriculum).forItem(item);
    final noun = item is Noun ? item : null;
    final details = <String>[
      if (noun != null && noun.isPluralOnly) 'Plural only',
      if (noun != null && noun.plural != null) 'Plural: die ${noun.plural}',
      if (noun != null && noun.number == NounNumber.singularOnly)
        'Singular only',
    ];
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: t.endingTint,
                  borderRadius: BorderRadius.circular(StufeTokens.radiusSm),
                ),
                child: Text(
                  S.newItem,
                  style: tt.labelMedium?.copyWith(color: t.ending),
                ),
              ),
            ],
          ),
          const SizedBox(height: StufeTokens.lg),
          PromptWord(
            switch (item) {
              Noun(:final lemma) => lemma,
              Letter(:final glyph) => glyph,
              _ => item.display,
            },
            gender: noun?.gender,
            pluralOnly: noun?.isPluralOnly ?? false,
            showBadge: noun != null,
            speak: fb.speak ?? (item.hasGermanSpeech ? item.spoken : null),
          ),
          const SizedBox(height: StufeTokens.md),
          if (item is Letter)
            Text.rich(
              TextSpan(
                style: tt.titleMedium,
                children: [
                  TextSpan(
                    text: item.spokenName,
                    style: germanStyle(context, GermanRole.lemma),
                  ),
                  TextSpan(
                    text: ' [${item.ipa}] ',
                    style: context.stufeText.ipa,
                  ),
                  TextSpan(text: item.hint),
                ],
              ),
              textAlign: TextAlign.center,
            )
          else if (item is SoundRule)
            Text.rich(
              TextSpan(
                style: tt.titleMedium,
                children: [
                  TextSpan(
                    text: '[${item.ipa}] ',
                    style: context.stufeText.ipa,
                  ),
                  TextSpan(text: item.hint),
                ],
              ),
              textAlign: TextAlign.center,
            )
          else
            Text(
              item.english,
              textAlign: TextAlign.center,
              style: tt.headlineSmall,
            ),
          for (final d in details)
            GermanText(d, textAlign: TextAlign.center, role: GermanRole.body),
          if (item is SoundRule) ...[
            const SizedBox(height: StufeTokens.md),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: StufeTokens.md,
              children: [
                for (final ex in item.examples)
                  Text.rich(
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
                    style: germanStyle(context, GermanRole.lemma),
                  ),
              ],
            ),
          ],
          if (item is Verb && !item.meaningOnly) ...[
            const SizedBox(height: StufeTokens.md),
            Center(child: ConjugationTable(verb: item)),
          ],
          if (item is SequenceSet) ...[
            const SizedBox(height: StufeTokens.md),
            for (final id in item.orderedItemIds)
              GermanText(
                widget.curriculum.item(id)?.display ?? id,
                textAlign: TextAlign.center,
                role: GermanRole.lemma,
              ),
          ],
          if (fb.example != null) ...[
            const SizedBox(height: StufeTokens.lg),
            GermanText(
              fb.example!.de,
              role: GermanRole.body,
              style: const TextStyle(fontStyle: FontStyle.italic),
            ),
            Text(
              fb.example!.en,
              style: tt.bodyMedium?.copyWith(color: t.inkMuted),
            ),
          ],
          if (fb.ruleText != null) ...[
            const SizedBox(height: StufeTokens.md),
            MarkupText(fb.ruleText!, style: tt.bodyMedium),
          ],
          const SizedBox(height: StufeTokens.lg),
          if (_editing)
            TextField(
              controller: _note,
              maxLines: 2,
              decoration: const InputDecoration(labelText: S.mnemonic),
            )
          else
            TextButton.icon(
              onPressed: () => setState(() => _editing = true),
              icon: const Icon(Icons.lightbulb_outline),
              label: Text(_note.text.isEmpty ? S.addMnemonic : _note.text),
            ),
        ],
      ),
      bottom: FilledButton(
        onPressed: () => widget.onContinue(_note.text),
        child: const Text(S.continueLabel),
      ),
    );
  }
}
