// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:stufe/app/routes.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/text/text_helpers.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/features/learn/presentation/cubit/course_cubit.dart';

/// Learn: the course as a staircase of steps, one per topic, with the
/// next step marked (§3.2; docs/research IMPLEMENTATION_AUDIT LE1).
class CoursePage extends StatelessWidget {
  const CoursePage({super.key});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    return Scaffold(
      // Fallback from the spec: keep the app bar, set its title to the large
      // title role (the router and the tab tests rely on it).
      appBar: AppBar(title: Text(S.learn, style: tt.headlineMedium)),
      body: BlocBuilder<CourseCubit, CourseState>(
        builder: (context, state) => switch (state) {
          CourseLoading() => const Center(child: CircularProgressIndicator()),
          CourseFailed(:final message) => Center(child: Text(message)),
          final CourseReady s => RefreshIndicator(
            onRefresh: () => context.read<CourseCubit>().load(),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: StufeTokens.readingMaxWidth,
                ),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    StufeTokens.lg,
                    StufeTokens.sm,
                    StufeTokens.lg,
                    StufeTokens.xl,
                  ),
                  children: [
                    for (final (li, lesson) in s.course.lessons.indexed) ...[
                      if (li > 0) const SizedBox(height: StufeTokens.xxxl),
                      Text(lesson.title, style: tt.headlineSmall),
                      const SizedBox(height: StufeTokens.xs),
                      Text(
                        lesson.subtitle,
                        style: tt.bodyMedium?.copyWith(color: t.inkMuted),
                      ),
                      const SizedBox(height: StufeTokens.md),
                      for (final (i, topic) in lesson.topics.indexed)
                        if (s.topics[topic.id] case final TopicInfo info)
                          TopicCard(
                            info: info,
                            step: i + 1,
                            isNext: s.nextTopicId == topic.id,
                            onTap: () async {
                              await context.push(Routes.topic(topic.id));
                              if (context.mounted) {
                                await context.read<CourseCubit>().load();
                              }
                            },
                          ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        },
      ),
    );
  }
}

/// "3 of 30 started · 40% secure": the label folded into the value
/// (Refactoring UI, RUI-13); no percentage until something is secure.
String topicProgressLine(TopicInfo info) {
  final percent = (info.mastery * 100).floor();
  return nb(
    [
      S.topicStarted(info.introduced, info.itemCount),
      if (percent > 0) S.courseSecure(percent),
    ].join(' · '),
  );
}

/// One step of the staircase. The next step sits in a shaded well with an
/// accent marker and the word "Next", so it is the page's focal point
/// without relying on colour alone.
class TopicCard extends StatelessWidget {
  const TopicCard({
    required this.info,
    required this.step,
    required this.onTap,
    this.isNext = false,
    super.key,
  });

  final TopicInfo info;
  final int step;
  final bool isNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    final meta = tt.bodySmall?.copyWith(color: t.inkMuted);
    final radius = BorderRadius.circular(StufeTokens.radiusMd);
    return MergeSemantics(
      child: Material(
        color: isNext ? t.paperShade : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: StufeTokens.md,
              vertical: StufeTokens.md,
            ),
            child: Row(
              children: [
                _StepMarker(step: step, info: info, isNext: isNext),
                const SizedBox(width: StufeTokens.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(info.topic.title, style: tt.titleMedium),
                      Text.rich(
                        TextSpan(
                          children: [
                            if (isNext)
                              TextSpan(
                                text: '${S.learnNext} · ',
                                style: TextStyle(
                                  color: t.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            TextSpan(text: topicProgressLine(info)),
                          ],
                        ),
                        style: meta,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: t.inkMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The step number in a tile: outlined before the topic starts, shaded once
/// started, a check when every facet is secure, accent for the next step.
class _StepMarker extends StatelessWidget {
  const _StepMarker({
    required this.step,
    required this.info,
    required this.isNext,
  });

  final int step;
  final TopicInfo info;
  final bool isNext;

  static const double size = 40;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    final secure = info.mastery >= 1;
    final started = info.introduced > 0;
    final (Color? fill, Color? border) = isNext
        ? (t.accentContainer, t.accent)
        : secure
        ? (t.correctContainer, null)
        : started
        ? (t.paperShade, null)
        : (null, t.rule);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        border: border == null ? null : Border.all(color: border, width: 1.5),
        borderRadius: BorderRadius.circular(StufeTokens.radiusMd),
      ),
      child: secure && !isNext
          ? Icon(Icons.check, size: 20, color: t.correct)
          : Text(
              '$step',
              style: tt.titleSmall?.copyWith(
                color: started || isNext ? t.ink : t.inkMuted,
              ),
            ),
    );
  }
}
