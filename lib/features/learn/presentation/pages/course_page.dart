import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:stufe/app/routes.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/features/learn/presentation/cubit/course_cubit.dart';

/// Learn: lessons → topics, each with a mastery ring (§3.2).
class CoursePage extends StatelessWidget {
  const CoursePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(S.learn)),
      body: BlocBuilder<CourseCubit, CourseState>(
        builder: (context, state) => switch (state) {
          CourseLoading() => const Center(child: CircularProgressIndicator()),
          CourseFailed(:final message) => Center(child: Text(message)),
          final CourseReady s => RefreshIndicator(
            onRefresh: () => context.read<CourseCubit>().load(),
            child: ListView(
              padding: const EdgeInsets.all(StufeTokens.lg),
              children: [
                for (final lesson in s.course.lessons) ...[
                  Text(
                    lesson.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(
                    lesson.subtitle,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: context.tokens.inkMuted),
                  ),
                  const SizedBox(height: StufeTokens.md),
                  for (final topic in lesson.topics)
                    if (s.topics[topic.id] case final TopicInfo info)
                      Padding(
                        padding: const EdgeInsets.only(bottom: StufeTokens.sm),
                        child: TopicCard(
                          info: info,
                          onTap: () async {
                            await context.push(Routes.topic(topic.id));
                            if (context.mounted) {
                              await context.read<CourseCubit>().load();
                            }
                          },
                        ),
                      ),
                ],
              ],
            ),
          ),
        },
      ),
    );
  }
}

class MasteryRing extends StatelessWidget {
  const MasteryRing({required this.value, this.size = 44, super.key});
  final double value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final pct = (value * 100).round();
    return Semantics(
      label: '$pct percent mastered',
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: CircularProgressIndicator(
                value: value,
                strokeWidth: 4,
                backgroundColor: t.rule,
                color: t.correct,
              ),
            ),
            Text('$pct', style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class TopicCard extends StatelessWidget {
  const TopicCard({required this.info, required this.onTap, super.key});

  final TopicInfo info;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(StufeTokens.radiusMd),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(StufeTokens.lg),
          child: Row(
            children: [
              MasteryRing(value: info.mastery),
              const SizedBox(width: StufeTokens.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(info.topic.title, style: tt.titleMedium),
                    Text(
                      '${info.topic.subtitle} · '
                      '${info.introduced}/${info.itemCount} started',
                      style: tt.bodySmall?.copyWith(color: t.inkMuted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
