import 'dart:async';

import 'package:animations/animations.dart';
// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:stufe/app/di.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/motion.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/learn/presentation/widgets/guide_sheet.dart';
import 'package:stufe/features/practice/domain/entities/answer.dart';
import 'package:stufe/features/practice/domain/entities/evaluation.dart';
import 'package:stufe/features/practice/domain/services/answer_sounds.dart';
import 'package:stufe/features/practice/domain/usecases/session_usecases.dart';
import 'package:stufe/features/practice/presentation/bloc/session_bloc.dart';
import 'package:stufe/features/practice/presentation/exercises/exercise_view.dart';
import 'package:stufe/features/practice/presentation/widgets/feedback_panel.dart';
import 'package:stufe/features/practice/presentation/widgets/intro_card_view.dart';
import 'package:stufe/features/practice/presentation/widgets/say_it_button.dart';
import 'package:stufe/features/practice/presentation/widgets/session_widgets.dart';
import 'package:stufe/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';

/// One exercise per screen: a thin progress bar, the exercise, the answer
/// area, and the feedback panel sliding up after Check (§3.3).
class SessionView extends StatefulWidget {
  const SessionView({required this.onExit, super.key});

  /// Leaves the session screen.
  final VoidCallback onExit;

  @override
  State<SessionView> createState() => _SessionViewState();
}

class _SessionViewState extends State<SessionView> {
  int _shownKey = -1;

  /// Monotonic: response times must not jump with the wall clock (NTP,
  /// DST, a manual time change). Reset each time an exercise is shown.
  final _sinceShown = Stopwatch()..start();
  Duration? _audioEnd;
  bool _audioPlaying = false;
  bool _leechOpen = false;

  SpeechAvailabilityCubit get _speech =>
      context.read<SpeechAvailabilityCubit>();

  bool get _autoPlay => context.read<SettingsCubit>().state.autoPlay;

  void _sound(AnswerSound sound) {
    if (context.read<SettingsCubit>().state.answerSounds) {
      sl<AnswerSounds>().play(sound);
    }
  }

  /// What a verdict feels and sounds like: Android's confirm and reject
  /// patterns (API 30+; they follow the phone's touch-feedback setting) and
  /// a short tone. Colour, icon and text still carry it on their own.
  void _signalVerdict(PendingAttempt pending) {
    final (haptic, sound) = pending.isWrong
        ? (HapticFeedback.errorNotification, AnswerSound.wrong)
        : pending.evaluation is Almost && !pending.overridden
        ? (HapticFeedback.lightImpact, AnswerSound.almost)
        : (HapticFeedback.successNotification, AnswerSound.correct);
    unawaited(haptic());
    _sound(sound);
  }

  /// Starts the response timer for a newly shown exercise; prompt audio
  /// played before the first interaction is excluded (§4.9).
  void _onShown(SessionRunning s) {
    if (s.entryKey == _shownKey) {
      return;
    }
    _shownKey = s.entryKey;
    _sinceShown.reset();
    _audioEnd = null;
    final intro = s.intro;
    final audio =
        s.exercise?.promptAudio ??
        (intro != null && intro.hasGermanSpeech ? intro.spoken : null);
    if (audio != null && _autoPlay) {
      _audioPlaying = true;
      unawaited(
        _speech.speak(audio).whenComplete(() {
          _audioPlaying = false;
          _audioEnd = _sinceShown.elapsed;
        }),
      );
    }
  }

  int _responseMs() {
    final now = _sinceShown.elapsed;
    final start = _audioPlaying ? now : (_audioEnd ?? Duration.zero);
    final ms = (now - start).inMilliseconds;
    return ms < 0 ? 0 : ms;
  }

  void _submit(Answer answer) {
    context.read<SessionBloc>().add(
      AnswerSubmitted(answer, responseMs: _responseMs()),
    );
  }

  /// Ends the session straight away: every answer is already saved, so a
  /// "Finish?" dialog would only be clicked through out of habit
  /// (Designing Interfaces, Habituation). Today's Continue resumes.
  void _finish() {
    final bloc = context.read<SessionBloc>();
    if (bloc.state is! SessionRunning) {
      widget.onExit();
      return;
    }
    bloc.add(const SessionFinishRequested());
  }

  Future<void> _showLeech(LeechPrompt prompt) async {
    if (_leechOpen) {
      return;
    }
    _leechOpen = true;
    final bloc = context.read<SessionBloc>();
    var resolved = false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      // Optional, so it can be swiped away (Designing Interfaces: modal
      // only when the app cannot go on); that resolves without a hook.
      builder: (sheetContext) => LeechSheet(
        prompt: prompt,
        onDone: ({mnemonic, suspend = false}) {
          resolved = true;
          Navigator.pop(sheetContext);
          bloc.add(LeechResolved(mnemonic: mnemonic, suspend: suspend));
        },
      ),
    );
    if (!resolved) {
      bloc.add(const LeechResolved());
    }
    _leechOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SessionBloc, SessionState>(
      listener: (context, state) {
        if (state is SessionDone) {
          if (state.emptyReason == null) {
            unawaited(HapticFeedback.successNotification());
            _sound(AnswerSound.finished);
          }
          return;
        }
        if (state is! SessionRunning) {
          return;
        }
        if (state.leech != null) {
          unawaited(_showLeech(state.leech!));
        }
        if (state.notice != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.notice!)));
        }
        if (state.phase == SessionPhase.answering) {
          _onShown(state);
        }
        if (state.phase == SessionPhase.feedback && state.pending != null) {
          _signalVerdict(state.pending!);
        }
      },
      listenWhen: (a, b) =>
          (b is SessionDone && a is! SessionDone) ||
          b is SessionRunning &&
              (a is! SessionRunning ||
                  a.entryKey != b.entryKey ||
                  a.leech != b.leech ||
                  (a.phase != b.phase && b.phase == SessionPhase.feedback)),
      builder: (context, state) {
        if (state is SessionRunning &&
            state.phase == SessionPhase.feedback &&
            _autoPlay) {
          // Auto-play on reveal (§3.6), once per exercise.
          _autoPlayFeedback(state);
        }
        return PopScope(
          canPop: state is! SessionRunning,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              _finish();
            }
          },
          child: Scaffold(
            resizeToAvoidBottomInset: true,
            body: SafeArea(child: _body(context, state)),
          ),
        );
      },
    );
  }

  int _feedbackPlayedFor = -1;

  void _autoPlayFeedback(SessionRunning s) {
    if (_feedbackPlayedFor == s.entryKey) {
      return;
    }
    _feedbackPlayedFor = s.entryKey;
    final speak = s.pending?.exercise.feedback.speak;
    if (speak != null) {
      unawaited(_speech.speak(speak));
    }
  }

  Widget _body(BuildContext context, SessionState state) {
    final curriculum = context.read<CurriculumStore>().current;
    switch (state) {
      case SessionLoading():
        return const Center(child: CircularProgressIndicator());
      case SessionFailed(:final message):
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(StufeTokens.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(S.sessionFailed),
                Text(message),
                const SizedBox(height: StufeTokens.lg),
                FilledButton(
                  onPressed: widget.onExit,
                  child: const Text(S.backToToday),
                ),
              ],
            ),
          ),
        );
      case SessionDone(:final summary, :final emptyReason):
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: StufeTokens.sessionMaxWidth,
            ),
            child: SessionSummaryView(
              summary: summary,
              emptyReason: emptyReason,
              onDone: widget.onExit,
            ),
          ),
        );
      case final SessionRunning s:
        final bloc = context.read<SessionBloc>();
        final revealed = s.phase == SessionPhase.feedback;
        final exercise = s.exercise;
        Widget content;
        if (s.intro != null) {
          content = IntroCardView(
            key: ValueKey('intro-${s.entryKey}'),
            item: s.intro!,
            curriculum: curriculum,
            mnemonic: s.introMnemonic,
            onContinue: (m) => bloc.add(IntroContinued(mnemonic: m)),
          );
        } else if (exercise != null) {
          content = ExerciseView(
            key: ValueKey('exercise-${s.entryKey}'),
            exercise: exercise,
            revealed: revealed,
            previews: s.previews,
            onSubmit: _submit,
          );
        } else {
          content = const SizedBox.shrink();
        }
        final reduceMotion = MediaQuery.of(context).disableAnimations;
        return Column(
          children: [
            _TopBar(
              progress: s.progress,
              left: s.remaining,
              xp: s.xp,
              isRetry: s.isRetry,
              onClose: _finish,
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: StufeTokens.sessionMaxWidth,
                  ),
                  // Each new exercise slides in from the right, the last one
                  // out to the left: a sequence of steps (Material shared
                  // axis, from package:animations).
                  child: PageTransitionSwitcher(
                    duration: reduceMotion ? Duration.zero : StufeTokens.slow,
                    transitionBuilder: (child, primary, secondary) =>
                        SharedAxisTransition(
                          animation: primary,
                          secondaryAnimation: secondary,
                          transitionType: SharedAxisTransitionType.horizontal,
                          fillColor: Colors.transparent,
                          child: child,
                        ),
                    child: content,
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: reduceMotion ? Duration.zero : StufeTokens.normal,
              curve: StufeTokens.easeOut,
              alignment: Alignment.topCenter,
              child: revealed && s.pending != null
                  ? Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: StufeTokens.sessionMaxWidth,
                        ),
                        child: FeedbackPanel(
                          pending: s.pending!,
                          canOverride: s.canOverride,
                          onContinue: () => bloc.add(const FeedbackContinued()),
                          onOverride: () => bloc.add(const AnswerOverridden()),
                          onRule:
                              s.pending!.exercise.feedback.ruleTopicId == null
                              ? null
                              : () => showGuideSheet(
                                  context,
                                  topicId:
                                      s.pending!.exercise.feedback.ruleTopicId!,
                                  curriculum: curriculum,
                                ),
                          extra: SayItButton.forPending(context, s.pending!),
                        ),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        );
    }
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.progress,
    required this.left,
    required this.xp,
    required this.isRetry,
    required this.onClose,
  });

  final double progress;

  /// Entries still to go, current one included: how far is left is what
  /// people want to know (Designing Interfaces, Sequence Map).
  final int left;
  final int xp;
  final bool isRetry;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    final motion = MediaQuery.of(context).disableAnimations
        ? Duration.zero
        : StufeTokens.normal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, StufeTokens.lg, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: S.finish,
            icon: const Icon(Icons.close),
            onPressed: onClose,
          ),
          Expanded(
            child: Semantics(
              label:
                  'Progress ${(progress * 100).round()} percent, '
                  '${S.itemsLeft(left)}',
              // The bar's own "0" value would be read before the label.
              child: ExcludeSemantics(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: progress),
                  duration: motion,
                  curve: StufeTokens.easeOut,
                  builder: (context, v, _) => LinearProgressIndicator(value: v),
                ),
              ),
            ),
          ),
          const SizedBox(width: StufeTokens.md),
          ExcludeSemantics(
            child: Text(
              S.itemsLeft(left),
              key: const Key('session-left'),
              style: tt.labelMedium?.copyWith(color: t.inkMuted),
            ),
          ),
          const SizedBox(width: StufeTokens.md),
          if (isRetry)
            Text(S.retry, style: tt.labelMedium?.copyWith(color: t.almost))
          else
            Semantics(
              label: '$xp ${S.xpLabel}',
              excludeSemantics: true,
              child: Row(
                children: [
                  SettleOnChange(
                    value: xp,
                    child: Icon(Icons.bolt_rounded, size: 20, color: t.accent),
                  ),
                  TweenAnimationBuilder<int>(
                    key: const Key('session-xp'),
                    tween: IntTween(end: xp),
                    duration: motion,
                    builder: (context, v, _) => Text(
                      '$v',
                      // Stufe Sans figures are its default; it has no tnum tag.
                      style: tt.titleSmall,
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
