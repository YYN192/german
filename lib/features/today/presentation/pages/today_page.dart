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
import 'package:stufe/features/settings/presentation/pages/settings_pages.dart';
import 'package:stufe/features/speech/presentation/cubit/speech_availability_cubit.dart';
import 'package:stufe/features/today/domain/entities/today_plan.dart';
import 'package:stufe/features/today/domain/services/today_surface.dart';
import 'package:stufe/features/today/presentation/cubit/today_cubit.dart';
import 'package:stufe/features/today/presentation/widgets/today_widgets.dart';

/// Today: a dated page that says what today holds and starts it in one
/// tap (docs/TODAY_DECISION.md).
class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  static const primaryKey = Key('today-primary');
  static const secondaryKey = Key('today-secondary');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The same bar as the other tabs: the tab's name, its actions right.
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
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => context.read<TodayCubit>().load(),
          child: BlocBuilder<TodayCubit, TodayState>(
            builder: (context, state) => AnimatedSwitcher(
              duration: todayMotion(context, StufeTokens.fast),
              switchInCurve: StufeTokens.easeOut,
              child: switch (state) {
                TodayLoading() => const _Skeleton(key: ValueKey('loading')),
                TodayFailed(:final message) => _Failed(
                  key: const ValueKey('failed'),
                  message: message,
                ),
                final TodayReady s => _Ready(
                  key: const ValueKey('ready'),
                  state: s,
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Starts [action] and reloads Today when the learner comes back.
Future<void> _run(BuildContext context, TodayAction action) async {
  final location = switch (action) {
    StartGeneral() => Routes.session(),
    StartQuick(:final limit) => Routes.session(kind: 'quick', limit: limit),
    StartCatchUp(:final limit) => Routes.session(kind: 'catchup', limit: limit),
    PractiseWeak(:final itemIds) => Routes.session(
      kind: 'weak',
      items: itemIds,
    ),
    ReadGuide(:final topicId) => Routes.guide(topicId),
    PractiseTopic(:final topicId) => Routes.session(
      kind: 'topic',
      topic: topicId,
    ),
  };
  final cubit = context.read<TodayCubit>();
  await context.push(location);
  if (!cubit.isClosed) {
    await cubit.load();
  }
}

class _Ready extends StatelessWidget {
  const _Ready({required this.state, super.key});

  final TodayReady state;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= StufeTokens.twoPaneBreakpoint;
        final record = _Record(state: state, wide: wide);
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            wide ? StufeTokens.xxl + StufeTokens.lg : StufeTokens.lg,
            0,
            wide ? StufeTokens.xxl + StufeTokens.lg : StufeTokens.lg,
            StufeTokens.xxl,
          ),
          children: [
            if (wide)
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 7,
                        child: _PageColumn(state: state, wide: true),
                      ),
                      const SizedBox(width: 48),
                      Expanded(
                        flex: 5,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 64),
                          child: record,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              _PageColumn(state: state, wide: false),
              record,
            ],
          ],
        );
      },
    );
  }
}

/// The left column on wide screens; the top of the page on phones: the
/// header, the hero, the plan and the actions.
class _PageColumn extends StatelessWidget {
  const _PageColumn({required this.state, required this.wide});

  final TodayReady state;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final plan = state.plan;
    final large = MediaQuery.textScalerOf(context).scale(10) >= 16;
    final canSpeak = context.select(
      (SpeechAvailabilityCubit c) => c.state.tts.germanAvailable,
    );
    final lines = plan.lines.isEmpty
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: StufeTokens.md),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: wide ? 520 : double.infinity,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final l in plan.lines)
                    PlanLineView(l, key: ValueKey(l.kind)),
                ],
              ),
            ),
          );
    final note = _afterLinesNote(plan.hero);
    final actions = _Actions(plan: plan, wide: wide);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Own TalkBack nodes, so the header, the hero and the explainer are
        // read in page order instead of as one block.
        TodayHeader(
          streak: state.streak,
          xp: state.xp,
          today: state.today,
          surface: state.surface,
          welcomeBack: plan.welcomeBack,
          canSpeak: canSpeak,
          onSpeak: () => unawaited(
            context.read<SpeechAvailabilityCubit>().speak(
              [
                state.surface.germanDate,
                if (state.surface.slot != GreetingSlot.late &&
                    !plan.welcomeBack)
                  state.surface.germanGreeting,
              ].nonNulls.join('. '),
            ),
          ),
        ),
        const RuleLine(),
        AnimatedSwitcher(
          duration: todayMotion(context, StufeTokens.normal),
          switchInCurve: StufeTokens.easeOut,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topLeft,
            children: [...previous, ?current],
          ),
          child: KeyedSubtree(
            key: ValueKey(plan.hero),
            child: Semantics(
              container: true,
              child: _HeroView(hero: plan.hero, wide: wide),
            ),
          ),
        ),
        if (!large) ?lines,
        if (!large && note != null) note,
        if (actions.hasAny) actions,
        if (large) ?lines,
        if (large && note != null) note,
        if (plan.late &&
            plan.hero is! FinishedHero &&
            plan.hero is! NothingDueHero)
          const _Muted(S.lateNote),
        if (plan.hero is FirstRunHero)
          const Padding(
            padding: EdgeInsets.only(top: StufeTokens.lg),
            child: _Muted(S.firstRunExplainer),
          ),
        if (state.reminderOffer) const _ReminderOffer(),
        if (plan.extras.isNotEmpty || _closing(plan.hero)) _Extras(plan: plan),
      ],
    );
  }

  static bool _closing(TodayHero h) => h is FinishedHero || h is NothingDueHero;

  /// The line under the plan: the catch-up note and pace, or when the
  /// next reviews come.
  Widget? _afterLinesNote(TodayHero hero) => switch (hero) {
    CatchUpHero(welcome: true, :final minutes, :final pace) => _Muted(
      [S.catchUpNote, S.minutes(minutes), ?_pace(pace)].join(' '),
    ),
    CatchUpHero(welcome: false, :final pace) =>
      _pace(pace) == null ? null : _Muted(_pace(pace)!),
    FinishedHero(:final next) => _Ink(_next(next)),
    _ => null,
  };

  static String? _pace(CatchUpPace p) => switch (p) {
    CaughtUpIn(:final days) => S.paceLine(days),
    CatchUpSlow() => S.paceLong,
    NoPaceLine() => null,
  };

  static String _next(NextReviews n) => switch (n) {
    ReviewsTomorrow(:final count, :final minutes) => S.tomorrow(count, minutes),
    CatchUpTomorrow(:final take, :final waiting) => S.catchUpTomorrow(
      take,
      waiting,
    ),
    ReviewsOn(:final localDay) => S.nextOn(DateFormat.EEEE().format(localDay)),
    NothingScheduled() => S.nothingScheduled,
  };
}

class _HeroView extends StatelessWidget {
  const _HeroView({required this.hero, required this.wide});

  final TodayHero hero;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final (String title, String? sub, bool ink) = switch (hero) {
      FirstRunHero(:final newItems, :final minutes) => (
        S.firstRunHero,
        S.firstRunSub(
          newItems.topicTitle ?? '',
          newItems.count,
          newItems.noun(newItems.count),
          minutes,
        ),
        false,
      ),
      PlanHero(
        :final reviews,
        :final newItems,
        :final minutes,
        :final note,
        :final cap,
      ) =>
        switch (note) {
          PlanNote.none => (
            S.planBoth(reviews, newItems.count),
            S.minutes(minutes),
            false,
          ),
          PlanNote.capReached => (
            S.planReviews(reviews),
            '${S.minutes(minutes)} ${S.capReached(cap)}',
            false,
          ),
          PlanNote.courseIntroduced => (
            S.planReviews(reviews),
            '${S.minutes(minutes)} ${S.courseIntroduced}',
            false,
          ),
          PlanNote.newOnly => (
            S.planNew(newItems.count),
            '${S.newOnlySub(newItems.topicTitle ?? '')} ${S.minutes(minutes)}',
            false,
          ),
        },
      ContinueHero(:final done, :final left, :final minutes) => (
        S.continuing(done, left),
        S.minutes(minutes),
        false,
      ),
      CatchUpHero(welcome: true, :final recallTenths) => (
        S.welcomeBack,
        recallTenths == null
            ? null
            : recallTenths >= 10
            ? S.recallAll
            : recallTenths >= 5
            ? S.recallHigh(recallTenths)
            : S.recallLow(recallTenths),
        true,
      ),
      CatchUpHero(welcome: false, :final take, :final due, :final minutes) => (
        S.overloadedHero(take, due),
        '${S.overloadedSub} ${S.minutes(minutes)}',
        false,
      ),
      FinishedHero(:final answers, :final firstTryCorrect, :final minutes) => (
        S.finishedHero,
        S.finishedStats(answers, firstTryCorrect, minutes),
        false,
      ),
      NothingDueHero(:final next) => (
        S.nothingDueHero,
        _PageColumn._next(next),
        false,
      ),
    };
    return TodayHeroText(title: title, sub: sub, subInk: ink, wide: wide);
  }
}

/// The one primary button and "Just 5 minutes".
class _Actions extends StatelessWidget {
  const _Actions({required this.plan, required this.wide});

  final TodayPlan plan;
  final bool wide;

  bool get hasAny => plan.primary != null || plan.secondary != null;

  String get _label => switch ((plan.primary, plan.hero)) {
    (StartGeneral(), FirstRunHero()) => S.btnBegin,
    (StartGeneral(), ContinueHero()) => S.btnContinue,
    (StartCatchUp(), CatchUpHero(welcome: true)) => S.btnCatchUp,
    _ => S.btnStart,
  };

  @override
  Widget build(BuildContext context) {
    final primary = plan.primary;
    final secondary = plan.secondary;
    final button = primary == null
        ? null
        : FilledButton(
            key: TodayPage.primaryKey,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(StufeTokens.radiusMd + 4),
              ),
              textStyle: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            onPressed: () => _run(context, primary),
            child: Text(_label, textAlign: TextAlign.center),
          );
    final five = secondary == null
        ? null
        : TextButton(
            key: TodayPage.secondaryKey,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, StufeTokens.tapTarget),
            ),
            onPressed: () => _run(context, secondary),
            child: const Text(S.btnFive),
          );
    return Padding(
      padding: const EdgeInsets.only(top: StufeTokens.lg),
      child: wide
          ? ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Row(
                children: [
                  if (button != null) Expanded(child: button),
                  if (five != null) ...[
                    const SizedBox(width: StufeTokens.lg),
                    five,
                  ],
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [?button, ?five],
            ),
    );
  }
}

/// Optional extras after the day is done: always practice or the next
/// guide, never busywork.
class _Extras extends StatelessWidget {
  const _Extras({required this.plan});

  final TodayPlan plan;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final extras = plan.extras;
    return Padding(
      padding: const EdgeInsets.only(top: StufeTokens.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const RuleLine(),
          if (extras.isEmpty)
            const _Muted(S.allForToday)
          else ...[
            Semantics(
              container: true,
              header: true,
              child: Text(
                S.ifYouWantMore,
                style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: StufeTokens.sm),
            for (final e in extras)
              TodayLinkRow(
                label: switch (e) {
                  PractiseWeak(:final itemIds) => S.practiseSlipping(
                    itemIds.length,
                  ),
                  ReadGuide(:final title) => S.readGuide(title),
                  PractiseTopic(:final title) => S.practiseStep(title),
                  _ => S.btnStart,
                },
                onTap: () => _run(context, e),
              ),
          ],
        ],
      ),
    );
  }
}

/// The record: this week, the course step, the slipping words, the TTS
/// banner. Below the page on phones; the right column when wide.
class _Record extends StatelessWidget {
  const _Record({required this.state, required this.wide});

  final TodayReady state;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final week = state.week;
    final course = state.course;
    final spots = state.weakSpots;
    final closing =
        state.plan.hero is FinishedHero || state.plan.hero is NothingDueHero;
    final children = <Widget>[
      if (week != null) WeekStrip(week, forgiven: state.streak.forgiven),
      if (course != null)
        CourseStepView(
          course,
          onOpen: () => context.push(
            course.guideOpened
                ? Routes.topic(course.topicId)
                : Routes.guide(course.topicId),
          ),
        ),
      // In the finished state the extras already offer the practice.
      if (spots.isNotEmpty && !closing)
        SlippingWords(
          spots: spots,
          onWord: (id) => context.push(Routes.word(id)),
          onPractise: () =>
              _run(context, PractiseWeak([for (final s in spots) s.itemId])),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, w) in children.indexed) ...[
          if (i > 0 || !wide) const RuleLine(),
          w,
        ],
        const _TtsBanner(),
      ],
    );
  }
}

/// A loose line of muted text. Every loose line is its own TalkBack node,
/// so the page reads in order instead of collecting stray text into the
/// column's node.
class _Muted extends StatelessWidget {
  const _Muted(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: Padding(
      padding: const EdgeInsets.only(top: StufeTokens.sm),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: context.tokens.inkMuted),
      ),
    ),
  );
}

class _Ink extends StatelessWidget {
  const _Ink(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: Padding(
      padding: const EdgeInsets.only(top: StufeTokens.md),
      child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
    ),
  );
}

/// "Want a reminder at 19:00 each day?" Shown once ever.
class _ReminderOffer extends StatelessWidget {
  const _ReminderOffer();

  @override
  Widget build(BuildContext context) {
    final minutes = context.select(
      (SettingsCubit c) => c.state.reminderMinutes,
    );
    Future<void> answer(bool yes) async {
      final settings = context.read<SettingsCubit>();
      await settings.update((s) => s.copyWith(reminderOfferShown: true));
      if (yes && context.mounted) {
        await ReminderTiles.setEnabled(context, true);
      }
    }

    return Padding(
      padding: const EdgeInsets.only(top: StufeTokens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            container: true,
            child: Text(
              S.reminderOffer(ReminderTiles.formatMinutes(context, minutes)),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          Wrap(
            spacing: StufeTokens.sm,
            children: [
              TextButton(
                onPressed: () => answer(true),
                child: const Text(S.reminderSet),
              ),
              TextButton(
                onPressed: () => answer(false),
                child: const Text(S.reminderNo),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Three rule lines, shown only if loading takes longer than 120 ms.
class _Skeleton extends StatefulWidget {
  const _Skeleton({super.key});

  @override
  State<_Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<_Skeleton> {
  Timer? _timer;
  var _visible = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 120), () {
      if (mounted) {
        setState(() => _visible = true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(StufeTokens.lg),
      children: [
        if (_visible)
          for (var i = 0; i < 3; i++) const RuleLine(vertical: StufeTokens.xl),
      ],
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(StufeTokens.lg),
      children: [
        const SizedBox(height: StufeTokens.xxl),
        TodayHeroText(title: S.loadFailed, sub: message),
        const SizedBox(height: StufeTokens.lg),
        FilledButton(
          key: TodayPage.primaryKey,
          onPressed: () => context.read<TodayCubit>().load(),
          child: Text(S.btnRetry, style: tt.titleMedium),
        ),
      ],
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
      padding: const EdgeInsets.only(top: StufeTokens.xl),
      child: Container(
        decoration: BoxDecoration(
          color: t.almostContainer,
          borderRadius: BorderRadius.circular(StufeTokens.radiusMd),
        ),
        padding: const EdgeInsets.all(StufeTokens.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.volume_off_outlined, color: t.almost),
                const SizedBox(width: StufeTokens.sm),
                Expanded(child: Text(S.ttsMissingTitle, style: tt.titleMedium)),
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
    );
  }
}
