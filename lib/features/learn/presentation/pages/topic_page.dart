// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:stufe/app/routes.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/theme/stufe_type.dart';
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
                  Text(topic.subtitle, style: tt.bodyLarge),
                  Text(
                    topicProgressLine(info),
                    style: tt.bodyMedium?.copyWith(color: t.inkMuted),
                  ),
                  const SizedBox(height: StufeTokens.xl),
                  ..._actions(
                    hasGuide: curriculum.guideFor(topicId) != null,
                    guideFirst: !info.guideOpened,
                    readGuide: () => go(Routes.guide(topicId)),
                    practise: () =>
                        go(Routes.session(kind: 'topic', topic: topicId)),
                  ),
                  const SizedBox(height: StufeTokens.sm),
                  Text(
                    S.topicActionsNote,
                    style: tt.bodySmall?.copyWith(color: t.inkMuted),
                  ),
                  const SizedBox(height: StufeTokens.xxl),
                  Text(S.topicItems, style: tt.labelSmall),
                  const SizedBox(height: StufeTokens.xs),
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

/// One primary action and one secondary (Refactoring UI, RUI-16): the
/// guide leads until it has been opened, then practice does.
List<Widget> _actions({
  required bool hasGuide,
  required bool guideFirst,
  required VoidCallback readGuide,
  required VoidCallback practise,
}) {
  const guide = Text(S.topicReadGuide);
  const practice = Text(S.topicPractise);
  final buttons = hasGuide && guideFirst
      ? [
          FilledButton(onPressed: readGuide, child: guide),
          OutlinedButton(onPressed: practise, child: practice),
        ]
      : [
          FilledButton(onPressed: practise, child: practice),
          if (hasGuide) OutlinedButton(onPressed: readGuide, child: guide),
        ];
  return [
    for (final (i, b) in buttons.indexed) ...[
      if (i > 0) const SizedBox(height: StufeTokens.sm),
      b,
    ],
  ];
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
    final lemmaStyle = context.stufeText.lemma;
    final Widget title = switch (item) {
      Noun(:final lemma, :final gender, :final isPluralOnly) => NounLabel(
        lemma: lemma,
        gender: gender,
        plural: isPluralOnly,
        style: lemmaStyle,
        badgeSize: GenderBadgeSize.small,
      ),
      _ => GermanText(item.display, role: GermanRole.lemma),
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      title: title,
      // Letters are their own "translation" (A = A); say it once.
      subtitle: item.english == item.display
          ? null
          : Text(
              item.english,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.bodyMedium?.copyWith(color: t.inkMuted),
            ),
      trailing: Text(
        label,
        style: tt.labelMedium?.copyWith(
          color: label == 'mastered' ? t.correct : t.inkMuted,
        ),
      ),
    );
  }
}
