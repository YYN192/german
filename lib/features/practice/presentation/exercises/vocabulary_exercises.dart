import 'package:flutter/material.dart';

import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/widgets/gender_badge.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/exercise.dart';
import 'package:stufe/features/practice/presentation/exercises/common.dart';
import 'package:stufe/features/speech/presentation/widgets/speaker_button.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// E01: think, Show, then Again · Hard · Good · Easy with interval previews.
class FlashcardView extends ExerciseWidget {
  const FlashcardView({
    required this.exercise,
    required this.previews,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final FlashcardExercise exercise;
  final Map<Rating, String> previews;

  @override
  State<FlashcardView> createState() => _FlashcardViewState();
}

class _FlashcardViewState extends State<FlashcardView> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final theme = Theme.of(context);
    final t = context.tokens;
    final fb = e.feedback;
    return ExerciseLayout(
      prompt: Column(
        children: [
          PromptWord(
            e.front,
            gender: e.gender,
            pluralOnly: e.pluralOnly,
            showBadge: e.gender != null || e.pluralOnly,
            speak: e.frontGerman ? fb.speak : null,
          ),
          AnimatedSwitcher(
            duration: MediaQuery.of(context).disableAnimations
                ? Duration.zero
                : StufeTokens.normal,
            switchInCurve: StufeTokens.easeOut,
            child: !_shown
                ? const SizedBox(height: StufeTokens.xl)
                : Padding(
                    key: const ValueKey('back'),
                    padding: const EdgeInsets.only(top: StufeTokens.xl),
                    child: Column(
                      children: [
                        Divider(color: t.rule),
                        const SizedBox(height: StufeTokens.md),
                        Text(
                          e.back,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall,
                        ),
                        for (final d in e.details)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: GermanText(
                              d,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                        if (fb.example != null) ...[
                          const SizedBox(height: StufeTokens.lg),
                          GermanText(
                            fb.example!.de,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          Text(
                            fb.example!.en,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: t.inkMuted,
                            ),
                          ),
                        ],
                        if (fb.ruleText != null) ...[
                          const SizedBox(height: StufeTokens.md),
                          Text(
                            fb.ruleText!,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                        if (fb.mnemonic != null) ...[
                          const SizedBox(height: StufeTokens.md),
                          MnemonicLine(fb.mnemonic!),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
      bottom: !_shown
          ? FilledButton(
              onPressed: () => setState(() => _shown = true),
              child: const Text(S.show),
            )
          : _RatingButtons(
              previews: widget.previews,
              onRate: widget.revealed
                  ? null
                  : (r) => widget.onSubmit(SelfGradeAnswer(r)),
            ),
    );
  }
}

class _RatingButtons extends StatelessWidget {
  const _RatingButtons({required this.previews, required this.onRate});

  final Map<Rating, String> previews;
  final void Function(Rating)? onRate;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    const labels = {
      Rating.again: S.again,
      Rating.hard: S.hard,
      Rating.good: S.good,
      Rating.easy: S.easy,
    };
    final colors = {
      Rating.again: t.wrong,
      Rating.hard: t.almost,
      Rating.good: t.correct,
      Rating.easy: t.der,
    };
    return Row(
      children: [
        for (final r in Rating.values)
          Expanded(
            child: Padding(
              // 8 dp between grades: a slip to the neighbour reschedules
              // the card wrongly (TW-07).
              padding: const EdgeInsets.symmetric(horizontal: StufeTokens.xs),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors[r],
                  side: BorderSide(color: colors[r]!, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onPressed: onRate == null ? null : () => onRate!(r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      labels[r]!,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    if (previews[r] != null)
                      Text(
                        previews[r]!,
                        style: TextStyle(fontSize: 12, color: t.inkMuted),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

Widget _optionLabel(ChoiceOption o, TextTheme tt) {
  if (o.german && (o.gender != null || o.plural)) {
    final space = o.text.indexOf(' ');
    final rest = space > 0 ? o.text.substring(space + 1) : o.text;
    return NounLabel(
      lemma: rest,
      gender: o.gender,
      plural: o.plural,
      style: tt.titleLarge,
    );
  }
  return o.german
      ? GermanText(o.text, style: tt.titleLarge)
      : Text(o.text, style: tt.titleMedium);
}

/// E02 and the E08 audio → meaning variant.
class MeaningChoiceView extends ExerciseWidget {
  const MeaningChoiceView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final MeaningChoiceExercise exercise;

  @override
  State<MeaningChoiceView> createState() => _MeaningChoiceViewState();
}

class _MeaningChoiceViewState extends State<MeaningChoiceView> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final tt = Theme.of(context).textTheme;
    final prompt = e.audioOnly
        ? Center(
            child: SpeakerButton(
              e.feedback.speak ?? e.prompt,
              size: 64,
              label: 'Play the word',
            ),
          )
        : e.promptGerman
        ? PromptWord(
            e.prompt,
            gender: e.promptGender,
            pluralOnly: e.promptPluralOnly,
            showBadge: e.promptGender != null || e.promptPluralOnly,
            speak: e.feedback.speak,
          )
        : Text(e.prompt, textAlign: TextAlign.center, style: tt.headlineMedium);
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Instruction(e.instruction ?? S.whatItMeans),
          prompt,
          if (e.audioOnly && widget.revealed)
            Padding(
              padding: const EdgeInsets.only(top: StufeTokens.sm),
              child: GermanText(
                e.prompt,
                textAlign: TextAlign.center,
                style: tt.headlineSmall,
              ),
            ),
        ],
      ),
      choices: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < e.options.length; i++)
            ChoiceButton(
              state: choiceStateFor(
                i,
                picked: _picked,
                correct: e.correctIndex,
                revealed: widget.revealed,
              ),
              semanticLabel: e.options[i].text,
              onTap: widget.revealed
                  ? null
                  : () {
                      setState(() => _picked = i);
                      widget.onSubmit(ChoiceAnswer(i));
                    },
              child: _optionLabel(e.options[i], tt),
            ),
        ],
      ),
    );
  }
}

/// E03: English → type the German.
class TypedProductionView extends ExerciseWidget {
  const TypedProductionView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final TypedProductionExercise exercise;

  @override
  State<TypedProductionView> createState() => _TypedProductionViewState();
}

class _TypedProductionViewState extends State<TypedProductionView> {
  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final tt = Theme.of(context).textTheme;
    final instruction = switch (e.shape) {
      ProductionShape.nounWithArticle => 'Type der/die/das + the noun',
      ProductionShape.pronoun => 'Type the German pronoun',
      ProductionShape.word => 'Type the German',
      ProductionShape.phrase => 'Type the German',
    };
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Instruction(instruction),
          Text(e.prompt, textAlign: TextAlign.center, style: tt.headlineMedium),
          if (e.categoryHint != null)
            Padding(
              padding: const EdgeInsets.only(top: StufeTokens.sm),
              child: Text(
                '(${e.categoryHint})',
                textAlign: TextAlign.center,
                style: tt.bodyLarge?.copyWith(color: context.tokens.inkMuted),
              ),
            ),
        ],
      ),
      bottom: widget.revealed
          ? null
          : TypedAnswerBar(
              hintMask: e.hintMask,
              onCheck: (text, hints) =>
                  widget.onSubmit(TextAnswer(text, hintsUsed: hints)),
            ),
    );
  }
}

/// E04: three big buttons, colour- and shape-coded.
class ArticleView extends ExerciseWidget {
  const ArticleView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final ArticleExercise exercise;

  @override
  State<ArticleView> createState() => _ArticleViewState();
}

class _ArticleViewState extends State<ArticleView> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Instruction(e.sprint ? 'Article sprint' : S.pickArticle),
          GermanText(
            e.noun.lemma,
            textAlign: TextAlign.center,
            style: tt.displaySmall,
          ),
          const SizedBox(height: StufeTokens.xs),
          Text(
            e.noun.english,
            textAlign: TextAlign.center,
            style: tt.bodyMedium?.copyWith(color: t.inkMuted),
          ),
        ],
      ),
      bottom: Row(
        children: [
          for (final (i, g) in Gender.values.indexed)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ArticleButton(
                  gender: g,
                  state: choiceStateFor(
                    i,
                    picked: _picked,
                    correct: e.correctIndex,
                    revealed: widget.revealed,
                  ),
                  onTap: widget.revealed
                      ? null
                      : () {
                          setState(() => _picked = i);
                          widget.onSubmit(ChoiceAnswer(i));
                        },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One of the three der/die/das buttons (E04, E06).
class ArticleButton extends StatelessWidget {
  const ArticleButton({
    required this.gender,
    required this.state,
    required this.onTap,
    super.key,
  });

  final Gender gender;
  final ChoiceState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final border = switch (state) {
      ChoiceState.pickedCorrect || ChoiceState.revealCorrect => t.correct,
      ChoiceState.pickedWrong => t.wrong,
      _ => t.rule,
    };
    return Semantics(
      button: true,
      label: GenderBadge.semanticLabel(gender),
      excludeSemantics: true,
      child: Material(
        color: t.paperRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(StufeTokens.radiusMd),
          side: BorderSide(
            color: border,
            width: state == ChoiceState.idle ? 1.5 : 3,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(StufeTokens.radiusMd),
          onTap: onTap,
          child: SizedBox(
            height: 88,
            child: Center(
              child: Opacity(
                opacity: state == ChoiceState.dimmed ? 0.5 : 1,
                child: GenderBadge(gender: gender, size: GenderBadgeSize.large),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// E05: type the plural, or pick it on first sight.
class PluralView extends ExerciseWidget {
  const PluralView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final PluralExercise exercise;

  @override
  State<PluralView> createState() => _PluralViewState();
}

class _PluralViewState extends State<PluralView> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final tt = Theme.of(context).textTheme;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Instruction(e.isChoice ? S.pickPlural : S.typePlural),
          Center(
            child: NounLabel(
              lemma: e.noun.lemma,
              gender: e.noun.gender,
              style: tt.displaySmall,
              badgeSize: GenderBadgeSize.large,
            ),
          ),
          const SizedBox(height: StufeTokens.xs),
          Text(
            e.noun.english,
            textAlign: TextAlign.center,
            style: tt.bodyMedium?.copyWith(color: context.tokens.inkMuted),
          ),
        ],
      ),
      choices: !e.isChoice
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < e.options.length; i++)
                  ChoiceButton(
                    state: choiceStateFor(
                      i,
                      picked: _picked,
                      correct: e.correctIndex,
                      revealed: widget.revealed,
                    ),
                    semanticLabel: 'die ${e.options[i]}',
                    onTap: widget.revealed
                        ? null
                        : () {
                            setState(() => _picked = i);
                            widget.onSubmit(ChoiceAnswer(i));
                          },
                    child: NounLabel(
                      lemma: e.options[i],
                      gender: null,
                      plural: true,
                      style: tt.titleLarge,
                    ),
                  ),
              ],
            ),
      bottom: e.isChoice || widget.revealed
          ? null
          : TypedAnswerBar(
              label: 'die …',
              onCheck: (text, hints) =>
                  widget.onSubmit(TextAnswer(text, hintsUsed: hints)),
            ),
    );
  }
}

/// E05b: singular only / plural only / has both.
class NumberCheckView extends ExerciseWidget {
  const NumberCheckView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final NumberCheckExercise exercise;

  @override
  State<NumberCheckView> createState() => _NumberCheckViewState();
}

class _NumberCheckViewState extends State<NumberCheckView> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final tt = Theme.of(context).textTheme;
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Instruction(S.hasPlural),
          Center(
            child: NounLabel(
              lemma: e.noun.lemma,
              gender: e.noun.gender,
              plural: e.noun.isPluralOnly,
              style: tt.displaySmall,
              badgeSize: GenderBadgeSize.large,
            ),
          ),
        ],
      ),
      choices: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < NumberCheckExercise.options.length; i++)
            ChoiceButton(
              state: choiceStateFor(
                i,
                picked: _picked,
                correct: e.correctIndex,
                revealed: widget.revealed,
              ),
              onTap: widget.revealed
                  ? null
                  : () {
                      setState(() => _picked = i);
                      widget.onSubmit(ChoiceAnswer(i));
                    },
              child: Text(
                NumberCheckExercise.options[i],
                style: tt.titleMedium,
              ),
            ),
        ],
      ),
    );
  }
}

/// E07: a sentence with a gap.
class ClozeView extends ExerciseWidget {
  const ClozeView({
    required this.exercise,
    required super.onSubmit,
    required super.revealed,
    super.key,
  });

  final ClozeExercise exercise;

  @override
  State<ClozeView> createState() => _ClozeViewState();
}

class _ClozeViewState extends State<ClozeView> {
  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    final gapWords = e.answer.split(' ').length;
    final gap = List.filled(gapWords, '_____').join(' ');
    return ExerciseLayout(
      prompt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Instruction(S.fillGap),
          Semantics(
            label: '${e.before} blank ${e.after}',
            child: Text.rich(
              TextSpan(
                style: tt.headlineSmall,
                children: [
                  TextSpan(text: e.before),
                  TextSpan(
                    text: widget.revealed ? e.answer : gap,
                    style: TextStyle(
                      color: widget.revealed ? t.correct : t.ending,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(text: e.after),
                ],
              ),
              locale: const Locale('de'),
              textAlign: TextAlign.center,
            ),
          ),
          if (e.hint != null)
            Padding(
              padding: const EdgeInsets.only(top: StufeTokens.sm),
              child: Text(
                e.hint!,
                textAlign: TextAlign.center,
                style: tt.bodyLarge?.copyWith(color: t.inkMuted),
              ),
            ),
          const SizedBox(height: StufeTokens.md),
          Text(
            e.english,
            textAlign: TextAlign.center,
            style: tt.bodyMedium?.copyWith(color: t.inkMuted),
          ),
        ],
      ),
      bottom: widget.revealed
          ? null
          : TypedAnswerBar(
              onCheck: (text, hints) =>
                  widget.onSubmit(TextAnswer(text, hintsUsed: hints)),
            ),
    );
  }
}
