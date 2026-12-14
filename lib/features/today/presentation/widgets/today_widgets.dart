// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/text/text_helpers.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/widgets/gender_badge.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/core/widgets/stat_chip.dart';
import 'package:stufe/features/progress/domain/services/streak.dart';
import 'package:stufe/features/today/domain/entities/today_plan.dart';
import 'package:stufe/features/today/domain/services/study_week.dart';
import 'package:stufe/features/today/domain/services/today_surface.dart';
import 'package:stufe/features/today/presentation/cubit/today_cubit.dart';

/// Today's motion (150–250 ms, ease-out), or none with reduced motion.
Duration todayMotion(BuildContext context, Duration d) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : d;

/// A hairline, like the ruled lines of a notebook: the page's one
/// separating primitive (no cards, no shadows).
class RuleLine extends StatelessWidget {
  const RuleLine({super.key, this.vertical = StufeTokens.lg});

  final double vertical;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: vertical),
    child: Divider(height: 1, thickness: 1, color: context.tokens.rule),
  );
}

/// The date (German once its words are known, with tap-to-hear), then
/// "Page 41 · " and the greeting. The gear is in the app bar.
class TodayHeader extends StatelessWidget {
  const TodayHeader({
    required this.streak,
    required this.xp,
    required this.today,
    required this.surface,
    required this.welcomeBack,
    required this.canSpeak,
    required this.onSpeak,
    super.key,
  });

  final StreakInfo streak;
  final int xp;
  final DateTime today;
  final SurfaceText surface;
  final bool welcomeBack;
  final bool canSpeak;
  final VoidCallback onSpeak;

  String get _greeting {
    if (surface.slot == GreetingSlot.late) {
      return S.greetLate;
    }
    if (welcomeBack) {
      return S.welcomeBack;
    }
    return surface.germanGreeting ??
        switch (surface.slot) {
          GreetingSlot.morning => S.greetMorning,
          GreetingSlot.day => S.greetDay,
          GreetingSlot.evening => S.greetEvening,
          GreetingSlot.late => S.greetLate,
        };
  }

  bool get _greetingIsGerman =>
      surface.slot != GreetingSlot.late &&
      !welcomeBack &&
      surface.germanGreeting != null;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    final large = MediaQuery.textScalerOf(context).scale(10) >= 16;
    final muted = tt.bodyMedium?.copyWith(color: t.inkMuted);
    final german = surface.germanDate;
    final date = german ?? DateFormat('EEEE, d MMMM').format(today);
    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: StufeTokens.sm),
          Row(
            children: [
              Flexible(
                // The page's title, but quieter than the 28sp sentence below
                // it: two 28sp lines did not separate (DECISIONS 2026-12-09).
                child: Semantics(
                  header: true,
                  child: german != null
                      ? GermanText(
                          german,
                          role: GermanRole.lemma,
                          style: TextStyle(color: t.inkMuted),
                        )
                      : Text(
                          date,
                          style: tt.titleLarge?.copyWith(color: t.inkMuted),
                        ),
                ),
              ),
              if (surface.anyGerman && canSpeak)
                IconButton(
                  tooltip: S.hearInGerman,
                  icon: Icon(Icons.volume_up_outlined, color: t.inkMuted),
                  onPressed: onSpeak,
                ),
            ],
          ),
          if (!large)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: _greetingIsGerman
                  ? GermanText(
                      _greeting,
                      role: GermanRole.small,
                      style: TextStyle(color: t.inkMuted),
                    )
                  : Text(_greeting, style: muted),
            ),
          const SizedBox(height: StufeTokens.md),
          Wrap(
            spacing: StufeTokens.sm,
            runSpacing: StufeTokens.sm,
            children: [
              StatChip(
                key: const Key('today-streak'),
                icon: Icons.event_repeat_rounded,
                value: '${streak.current}',
                label: S.streakLabel,
                accent: streak.current > 0,
              ),
              StatChip(
                key: const Key('today-xp'),
                icon: Icons.bolt_rounded,
                value: NumberFormat.decimalPattern().format(xp),
                label: S.xpLabel,
                accent: xp > 0,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The hero sentence and the line under it.
class TodayHeroText extends StatelessWidget {
  const TodayHeroText({
    required this.title,
    this.sub,
    this.subInk = false,
    this.wide = false,
    super.key,
  });

  final String title;
  final String? sub;

  /// The recall line reads in ink, not muted.
  final bool subInk;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            balanceTail(nb(title)),
            style: wide ? tt.headlineLarge : tt.headlineMedium,
          ),
        ),
        if (sub != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              nb(sub!),
              style: tt.bodyLarge?.copyWith(color: subInk ? t.ink : t.inkMuted),
            ),
          ),
      ],
    );
  }
}

/// One ruled line of today's plan; crossing it off draws the strike from
/// left to right (200 ms).
class PlanLineView extends StatelessWidget {
  const PlanLineView(this.line, {super.key});

  final PlanLine line;

  String get _text => switch (line.kind) {
    PlanLineKind.reviews => S.lineReviews(line.count),
    PlanLineKind.newItems => S.lineNew(line.count, line.topicTitle),
    PlanLineKind.catchUp => S.lineCatchUp(line.count, line.of!),
  };

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    final duration = todayMotion(context, StufeTokens.normal);
    return Semantics(
      container: true,
      label: '$_text, ${line.done ? S.planDone : S.planNotDone}',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.rule)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: line.done ? 1 : 0),
          duration: duration,
          curve: StufeTokens.easeOut,
          builder: (context, p, _) => Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: Color.lerp(Colors.transparent, t.ink, p),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: Color.lerp(t.inkMuted, t.ink, p)!,
                    width: 1.6,
                  ),
                ),
                child: p > 0.5
                    ? Icon(Icons.check, size: 14, color: t.paper)
                    : null,
              ),
              const SizedBox(width: StufeTokens.md - 2),
              Flexible(
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    Text(
                      nb(_text),
                      style: tt.bodyLarge?.copyWith(
                        color: Color.lerp(t.ink, t.inkMuted, p),
                      ),
                    ),
                    if (p > 0)
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: p,
                            child: Container(height: 1.5, color: t.inkMuted),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Monday to Sunday: studied days are filled discs with a check, today an
/// outlined ring, past days without practice blank paper.
class WeekStrip extends StatelessWidget {
  const WeekStrip(this.week, {this.forgiven = const {}, super.key});

  final StudyWeek week;

  /// Rest days the streak forgave: a saffron ring instead of blank paper.
  final Set<DateTime> forgiven;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    final title = week.studied == 0
        ? S.weekTitle
        : week.goalReached
        ? S.weekGoalReached(week.studied)
        : S.weekOfTarget(week.studied, week.target);
    final studiedNames = [
      for (final (i, d) in week.days.indexed)
        if (week.marks[i] == WeekDayMark.studied) DateFormat.EEEE().format(d),
    ];
    final duration = todayMotion(context, StufeTokens.normal);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(nb(title), style: tt.labelSmall),
        const SizedBox(height: StufeTokens.sm),
        Semantics(
          container: true,
          label: S.weekSemantics(studiedNames, week.studied, week.target),
          excludeSemantics: true,
          child: Row(
            children: [
              for (final (i, d) in week.days.indexed)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        DateFormat.E().format(d).substring(0, 1),
                        style: tt.bodySmall?.copyWith(color: t.inkMuted),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 20,
                        child: Center(
                          child: forgiven.contains(d)
                              ? _forgivenMark(t)
                              : _mark(t, week.marks[i], duration),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (week.studied == 0)
          Padding(
            padding: const EdgeInsets.only(top: StufeTokens.sm),
            child: Text(
              S.weekFresh,
              style: tt.bodySmall?.copyWith(color: t.inkMuted),
            ),
          ),
      ],
    );
  }

  Widget _forgivenMark(StufeTokens t) => Tooltip(
    message: S.restDayForgiven,
    child: Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: t.accent, width: 1.6),
      ),
    ),
  );

  Widget _mark(StufeTokens t, WeekDayMark m, Duration duration) => switch (m) {
    WeekDayMark.studied || WeekDayMark.today => AnimatedContainer(
      duration: duration,
      curve: StufeTokens.easeOut,
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: m == WeekDayMark.studied ? t.accent : Colors.transparent,
        border: Border.all(
          color: m == WeekDayMark.studied ? t.accent : t.ink,
          width: 1.6,
        ),
      ),
      child: m == WeekDayMark.studied
          ? Icon(Icons.check, size: 13, color: t.paper)
          : null,
    ),
    WeekDayMark.rest => Container(width: 8, height: 2, color: t.rule),
    WeekDayMark.future => Container(
      width: 4,
      height: 4,
      decoration: BoxDecoration(color: t.rule, shape: BoxShape.circle),
    ),
  };
}

/// "Unit 1 · Step 7 of 19", the staircase of mastery, and the topic link.
class CourseStepView extends StatelessWidget {
  const CourseStepView(this.step, {required this.onOpen, super.key});

  final CourseStep step;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final percent = (step.mastery * 100).floor();
    final heading = step.allStarted
        ? S.courseAllStarted(step.unit, step.total)
        : S.courseStep(step.unit, step.step, step.total);
    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(child: Text(nb(heading), style: tt.labelSmall)),
                Text(
                  S.courseSecure(percent),
                  style: tt.bodyMedium?.copyWith(color: t.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: StufeTokens.sm + 2),
          ExcludeSemantics(
            child: SizedBox(
              height: 44,
              width: double.infinity,
              child: CustomPaint(
                painter: StaircasePainter(
                  steps: step.steps,
                  current: step.step - 1,
                  empty: t.rule,
                  fill: t.ink.withValues(alpha: 0.82),
                  outline: scheme.primary,
                ),
              ),
            ),
          ),
          Semantics(
            container: true,
            button: true,
            label: S.courseSemantics(
              step.unit,
              step.step,
              step.total,
              step.topicTitle,
              percent,
            ),
            // excludeSemantics drops the InkWell's tap: give it back (#10).
            onTap: onOpen,
            excludeSemantics: true,
            child: InkWell(
              onTap: onOpen,
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: StufeTokens.tapTarget,
                ),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: t.rule)),
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(step.topicTitle, style: tt.bodyLarge)),
                    Text(
                      '${step.guideOpened ? S.courseOpen : S.courseGuide} ›',
                      style: tt.bodyMedium?.copyWith(color: t.inkMuted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 19 (or however many) bars rising like stairs; each fills from the
/// bottom with its topic's mastery, the current one outlined.
class StaircasePainter extends CustomPainter {
  const StaircasePainter({
    required this.steps,
    required this.current,
    required this.empty,
    required this.fill,
    required this.outline,
  });

  final List<double> steps;
  final int current;
  final Color empty;
  final Color fill;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final n = steps.length;
    if (n == 0) {
      return;
    }
    const gap = 3.0;
    final w = (size.width - gap * (n - 1)) / n;
    for (var i = 0; i < n; i++) {
      final h = size.height * (0.3 + 0.7 * (n == 1 ? 1 : i / (n - 1)));
      final left = i * (w + gap);
      final bar = RRect.fromRectAndCorners(
        Rect.fromLTWH(left, size.height - h, w, h),
        topLeft: const Radius.circular(2),
        topRight: const Radius.circular(2),
      );
      canvas.drawRRect(bar, Paint()..color = empty);
      final filled = h * steps[i].clamp(0, 1);
      if (filled > 0) {
        canvas.drawRect(
          Rect.fromLTWH(left, size.height - filled, w, filled),
          Paint()..color = fill,
        );
      }
      if (i == current) {
        canvas.drawRRect(
          bar.inflate(1),
          Paint()
            ..color = outline
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(StaircasePainter old) =>
      old.steps != steps ||
      old.current != current ||
      old.empty != empty ||
      old.fill != fill ||
      old.outline != outline;
}

/// Up to five leeches as chips (each opens its word) and one action that
/// practises them.
class SlippingWords extends StatelessWidget {
  const SlippingWords({
    required this.spots,
    required this.onWord,
    required this.onPractise,
    super.key,
  });

  final List<WeakSpot> spots;
  final ValueChanged<String> onWord;
  final VoidCallback onPractise;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(S.slippingTitle, style: tt.titleSmall)),
            Text(
              '${spots.length}',
              style: tt.labelMedium?.copyWith(color: t.inkMuted),
            ),
          ],
        ),
        const SizedBox(height: StufeTokens.sm),
        Wrap(
          spacing: StufeTokens.sm,
          runSpacing: StufeTokens.sm,
          children: [
            for (final w in spots)
              ActionChip(
                tooltip: '${w.lapses} ${S.plural(w.lapses, 'lapse')}',
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (w.gender != null) ...[
                      GenderBadge(
                        gender: w.gender,
                        size: GenderBadgeSize.small,
                      ),
                      const SizedBox(width: StufeTokens.sm - 2),
                    ],
                    GermanText(w.lemma ?? w.display, role: GermanRole.small),
                  ],
                ),
                onPressed: () => onWord(w.itemId),
              ),
          ],
        ),
        TodayLinkRow(label: S.practiseThese(spots.length), onTap: onPractise),
      ],
    );
  }
}

/// A 48 dp ruled row with a chevron: extras and links.
class TodayLinkRow extends StatelessWidget {
  const TodayLinkRow({required this.label, required this.onTap, super.key});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: StufeTokens.tapTarget),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: t.rule)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              Icon(Icons.chevron_right, color: t.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}
