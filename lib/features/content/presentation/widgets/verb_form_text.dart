// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';

import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/theme/stufe_type.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/content/domain/services/conjugation.dart';

/// A verb form with the stem neutral, the ending underlined + tinted, and a
/// changed stem vowel in a second accent (§10). Same colours everywhere.
class VerbFormText extends StatelessWidget {
  const VerbFormText({
    required this.verb,
    required this.person,
    this.form,
    this.style,
    super.key,
  });

  final Verb verb;
  final Person person;
  final String? form;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // The German rule: forms are always set in the serif.
    final base = GermanText.resolve(context, style: style);
    final a = analyseForm(verb, person, form);
    final spans = <InlineSpan>[];
    final stem = a.stemPart;
    final vs = a.vowelStart;
    final ve = a.vowelEnd;
    if (vs != null && ve != null && ve <= stem.length) {
      spans
        ..add(TextSpan(text: stem.substring(0, vs), style: base))
        ..add(
          TextSpan(
            text: stem.substring(vs, ve),
            style: base.copyWith(
              color: t.vowelChange,
              backgroundColor: t.vowelChangeTint,
              fontWeight: FontWeight.w600,
            ),
          ),
        )
        ..add(TextSpan(text: stem.substring(ve), style: base));
    } else {
      spans.add(TextSpan(text: stem, style: base));
    }
    if (a.ending.isNotEmpty) {
      spans.add(
        TextSpan(
          text: a.ending,
          style: base.copyWith(
            color: t.ending,
            backgroundColor: t.endingTint,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.underline,
            decorationColor: t.ending,
          ),
        ),
      );
    }
    return Text.rich(
      TextSpan(children: spans, locale: GermanText.german),
      locale: const Locale('de'),
      semanticsLabel: a.form,
    );
  }
}

/// The six-row present-tense table of one verb.
class ConjugationTable extends StatelessWidget {
  const ConjugationTable({required this.verb, this.onSpeak, super.key});

  final Verb verb;
  final void Function(String text)? onSpeak;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GermanText(
              verb.infinitive,
              role: GermanRole.lemma,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: StufeTokens.sm),
            Flexible(
              child: Text(
                verb.english,
                style: tt.bodyMedium?.copyWith(color: t.inkMuted),
              ),
            ),
          ],
        ),
        const SizedBox(height: StufeTokens.xs),
        for (final p in Person.values)
          InkWell(
            onTap: onSpeak == null
                ? null
                : () => onSpeak!('${p.shortPronoun} ${verb.form(p)}'),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: StufeTokens.xs / 2),
              child: Row(
                children: [
                  SizedBox(
                    width: 92,
                    child: Text(
                      p.label,
                      style: tt.bodyMedium?.copyWith(color: t.inkMuted),
                    ),
                  ),
                  Expanded(
                    child: Wrap(
                      spacing: StufeTokens.xs,
                      children: [
                        for (final (i, f) in verb.accepted(p).indexed) ...[
                          if (i > 0)
                            Text(
                              '/',
                              style: tt.bodyMedium?.copyWith(color: t.inkMuted),
                            ),
                          VerbFormText(
                            verb: verb,
                            person: p,
                            form: f,
                            style: context.stufeText.lemma,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
