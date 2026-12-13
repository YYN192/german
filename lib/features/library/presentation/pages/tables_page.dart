// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/theme/stufe_type.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/core/widgets/system_insets.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/presentation/widgets/verb_form_text.dart';
import 'package:stufe/features/practice/presentation/exercises/audio_exercises.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';

/// Reference tables (§3.4): tap anything German to hear it.
class TablesPage extends StatelessWidget {
  const TablesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: _TablesAppBar(),
        body: TabBarView(
          children: [_Alphabet(), _Sounds(), _Verbs(), _Pronouns()],
        ),
      ),
    );
  }
}

class _TablesAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _TablesAppBar();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 48);

  @override
  Widget build(BuildContext context) {
    final label = Theme.of(context).textTheme.labelLarge;
    return AppBar(
      title: const Text('Tables'),
      bottom: TabBar(
        isScrollable: true,
        // Same weight in both states; ink against muted shows the choice.
        labelStyle: label,
        unselectedLabelStyle: label,
        labelColor: context.tokens.ink,
        unselectedLabelColor: context.tokens.inkMuted,
        tabs: const [
          Tab(text: 'Alphabet'),
          Tab(text: 'Sounds'),
          Tab(text: 'Verbs'),
          Tab(text: 'Pronouns'),
        ],
      ),
    );
  }
}

void _say(BuildContext context, String text) =>
    context.read<SpeechAvailabilityCubit>().speak(text);

/// The height of one line of [style] at the current text scale.
double _line(BuildContext context, TextStyle style) =>
    MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;

class _Alphabet extends StatelessWidget {
  const _Alphabet();

  @override
  Widget build(BuildContext context) {
    final letters = context
        .read<CurriculumStore>()
        .current
        .itemsOfType<Letter>()
        .toList();
    final tt = Theme.of(context).textTheme;
    return GridView.builder(
      padding: const EdgeInsets.all(StufeTokens.lg).withBottomInset(context),
      // Cell height follows the text size: the three lines, each scaled on
      // its own (Android 14 scales large text less than small), plus padding.
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 120,
        mainAxisSpacing: StufeTokens.sm,
        crossAxisSpacing: StufeTokens.sm,
        mainAxisExtent:
            _line(context, tt.displaySmall!) +
            _line(context, context.stufeText.small) +
            _line(context, context.stufeText.ipa) +
            2 * StufeTokens.xs +
            StufeTokens.sm,
      ),
      itemCount: letters.length,
      itemBuilder: (context, i) {
        final l = letters[i];
        return Semantics(
          button: true,
          label: '${l.glyph}: ${l.spokenName}',
          // excludeSemantics drops the InkWell's tap: give it back (#10).
          onTap: () => _say(context, l.spokenName),
          excludeSemantics: true,
          child: Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _say(context, l.spokenName),
              child: Padding(
                padding: const EdgeInsets.all(StufeTokens.xs),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GermanText(l.glyph, style: tt.displaySmall),
                    FittedBox(
                      child: GermanText(l.spokenName, role: GermanRole.small),
                    ),
                    FittedBox(
                      child: Text('[${l.ipa}]', style: context.stufeText.ipa),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Sounds extends StatelessWidget {
  const _Sounds();

  @override
  Widget build(BuildContext context) {
    final rules = context
        .read<CurriculumStore>()
        .current
        .itemsOfType<SoundRule>()
        .toList();
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    final de = context.stufeText;
    return ListView.separated(
      padding: const EdgeInsets.all(StufeTokens.lg).withBottomInset(context),
      itemCount: rules.length,
      separatorBuilder: (_, _) => Divider(color: t.rule),
      itemBuilder: (context, i) {
        final r = rules[i];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: StufeTokens.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Spellings can be long ("ch after i, e, ä …"): let them wrap.
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: r.spelling,
                      locale: GermanText.german,
                      style: GermanText.resolve(
                        context,
                        role: GermanRole.lemma,
                      ),
                    ),
                    TextSpan(text: '  [${r.ipa}]', style: de.ipa),
                  ],
                ),
                locale: const Locale('de'),
              ),
              Text(r.hint, style: tt.bodyMedium?.copyWith(color: t.inkMuted)),
              const SizedBox(height: StufeTokens.xs),
              Wrap(
                spacing: StufeTokens.sm,
                runSpacing: StufeTokens.xs,
                children: [
                  for (final w in r.examples)
                    ActionChip(
                      avatar: const Icon(Icons.volume_up_outlined, size: 18),
                      label: MarkedWordText(w, style: de.lemma),
                      tooltip: 'Play ${w.text}',
                      onPressed: () => _say(context, w.text),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Verbs extends StatelessWidget {
  const _Verbs();

  @override
  Widget build(BuildContext context) {
    final c = context.read<CurriculumStore>().current;
    final verbs = [
      for (final v in c.itemsOfType<Verb>())
        if (!v.isTransferOnly && !v.meaningOnly) v,
    ];
    return ListView.separated(
      padding: const EdgeInsets.all(StufeTokens.lg).withBottomInset(context),
      itemCount: verbs.length,
      separatorBuilder: (_, _) => const SizedBox(height: StufeTokens.lg),
      itemBuilder: (context, i) => ConjugationTable(
        verb: verbs[i],
        onSpeak: (text) => _say(context, text),
      ),
    );
  }
}

class _Pronouns extends StatelessWidget {
  const _Pronouns();

  @override
  Widget build(BuildContext context) {
    final pronouns = context
        .read<CurriculumStore>()
        .current
        .itemsOfType<PronounItem>()
        .toList();
    return ListView(
      padding: const EdgeInsets.all(StufeTokens.lg).withBottomInset(context),
      children: [
        for (final p in pronouns)
          ListTile(
            leading: SizedBox(
              width: 64,
              child: GermanText(p.pronoun, role: GermanRole.lemma),
            ),
            title: Text(p.english),
            subtitle: Text('verb form: ${p.person.label}'),
            trailing: const Icon(Icons.volume_up_outlined),
            onTap: () => _say(context, p.pronoun),
          ),
      ],
    );
  }
}
