import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:stufe/app/routes.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/widgets/gender_badge.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/learn/presentation/cubit/course_cubit.dart';
import 'package:stufe/features/learn/presentation/pages/course_page.dart';
import 'package:stufe/features/srs/domain/entities/study_card.dart';

/// A topic: Guide · Practice topic · Items (§3.2).
class TopicPage extends StatelessWidget {
  const TopicPage({required this.topicId, super.key});
  final String topicId;

  @override
  Widget build(BuildContext context) {
    final curriculum = context.read<CurriculumStore>().current;
    final topic = curriculum.topic(topicId);
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    if (topic == null) {
      return const Scaffold(body: Center(child: Text('Unknown topic')));
    }
    return Scaffold(
      appBar: AppBar(title: Text(topic.title)),
      body: BlocBuilder<CourseCubit, CourseState>(
        builder: (context, state) {
          if (state is! CourseReady) {
            return const Center(child: CircularProgressIndicator());
          }
          final info = state.topics[topicId]!;
          final items = curriculum
              .itemsInTopic(topicId)
              .where((i) => !i.isTransferOnly)
              .toList();
          Future<void> go(String loc) async {
            await context.push(loc);
            if (context.mounted) {
              await context.read<CourseCubit>().load();
            }
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: StufeTokens.readingMaxWidth,
              ),
              child: ListView(
                padding: const EdgeInsets.all(StufeTokens.lg),
                children: [
                  Row(
                    children: [
                      MasteryRing(value: info.mastery, size: 56),
                      const SizedBox(width: StufeTokens.lg),
                      Expanded(
                        child: Text(
                          '${topic.subtitle}\n'
                          '${info.introduced} of ${info.itemCount} items started',
                          style: tt.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: StufeTokens.xl),
                  _Section(
                    icon: Icons.menu_book_outlined,
                    title: '1. Guide',
                    subtitle: info.guideOpened
                        ? 'Read again: short cards with try-first questions'
                        : 'Start here: short cards with try-first questions',
                    onTap: () => go(Routes.guide(topicId)),
                  ),
                  _Section(
                    icon: Icons.fitness_center_outlined,
                    title: '2. Practice topic',
                    subtitle:
                        'A focused session with only this topic '
                        '(new items come in sets of 5)',
                    onTap: () =>
                        go(Routes.session(kind: 'topic', topic: topicId)),
                  ),
                  const SizedBox(height: StufeTokens.lg),
                  Text('3. Items', style: tt.titleMedium),
                  const SizedBox(height: StufeTokens.sm),
                  for (final item in items)
                    _ItemRow(
                      item: item,
                      cards: state.cards[item.id] ?? const [],
                      onTap: () => context.push(Routes.word(item.id)),
                    ),
                  if (items.isEmpty)
                    Text(
                      'No items yet.',
                      style: tt.bodyMedium?.copyWith(color: t.inkMuted),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: StufeTokens.sm),
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: StufeTokens.lg,
            vertical: StufeTokens.sm,
          ),
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }
}

/// new / learning / mastered.
String itemStateLabel(List<StudyCard> cards) {
  if (cards.isEmpty) {
    return 'new';
  }
  if (cards.every((c) => c.isMastered)) {
    return 'mastered';
  }
  if (cards.any((c) => c.state == CardState.review)) {
    return 'reviewing';
  }
  return 'learning';
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.cards,
    required this.onTap,
  });

  final ContentItem item;
  final List<StudyCard> cards;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    final label = itemStateLabel(cards);
    final Widget title = switch (item) {
      Noun(:final lemma, :final gender, :final isPluralOnly) => NounLabel(
        lemma: lemma,
        gender: gender,
        plural: isPluralOnly,
        style: tt.titleMedium,
        badgeSize: GenderBadgeSize.small,
      ),
      _ => GermanText(item.display, style: tt.titleMedium),
    };
    return ListTile(
      dense: true,
      onTap: onTap,
      title: title,
      subtitle: Text(
        item.english,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        label,
        style: tt.labelSmall?.copyWith(
          color: label == 'mastered' ? t.correct : t.inkMuted,
        ),
      ),
    );
  }
}
