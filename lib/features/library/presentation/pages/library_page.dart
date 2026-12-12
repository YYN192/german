// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:stufe/app/routes.dart';
import 'package:stufe/core/l10n/strings.dart';
import 'package:stufe/core/text/text_helpers.dart';
import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/widgets/gender_badge.dart';
import 'package:stufe/core/widgets/markup_text.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/content/domain/entities/enums.dart';
import 'package:stufe/features/library/domain/library_search.dart';
import 'package:stufe/features/library/presentation/cubit/library_cubit.dart';

/// Library: look things up (§3.4). Words, tables and the Sound lab.
class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('My card'),
        tooltip: 'Add your own card',
        onPressed: () => context.push(Routes.myCard),
      ),
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<LibraryCubit, LibraryState>(
          builder: (context, state) => CustomScrollView(
            slivers: [
              SliverPadding(
                // 12 dp: the title sits where Learn's app-bar title does.
                padding: const EdgeInsets.fromLTRB(
                  StufeTokens.lg,
                  StufeTokens.md,
                  StufeTokens.lg,
                  0,
                ),
                sliver: SliverList.list(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: StufeTokens.md),
                      child: Semantics(
                        header: true,
                        child: Text(
                          S.library,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                    ),
                    const _Shortcuts(),
                    _MyCardsRow(
                      count: context
                          .read<CurriculumStore>()
                          .current
                          .itemsInTopic(myCardsTopicId)
                          .length,
                    ),
                    const SizedBox(height: StufeTokens.lg),
                    _SearchField(initial: state.filter.query),
                    const SizedBox(height: StufeTokens.sm),
                    _FilterBar(filter: state.filter),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: StufeTokens.sm,
                      ),
                      child: Text(
                        state.loading
                            ? ''
                            : nb(S.libraryCount(state.entries.length)),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                  ],
                ),
              ),
              if (!state.loading && state.entries.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(StufeTokens.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nothing matches.',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: StufeTokens.xs),
                        Text(
                          S.noMatchesHint,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: context.tokens.inkMuted),
                        ),
                        const SizedBox(height: StufeTokens.sm),
                        TextButton(
                          onPressed: context.read<LibraryCubit>().clear,
                          child: const Text('Clear search and filters'),
                        ),
                      ],
                    ),
                  ),
                ),
              SliverList.builder(
                itemCount: state.entries.length,
                itemBuilder: (context, i) => _EntryTile(state.entries[i]),
              ),
              // Room for the "My card" button.
              const SliverToBoxAdapter(child: SizedBox(height: 88)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Shortcuts extends StatelessWidget {
  const _Shortcuts();

  @override
  Widget build(BuildContext context) {
    Widget card(IconData icon, String title, String sub, String route) =>
        Expanded(
          child: Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.push(route),
              child: Padding(
                padding: const EdgeInsets.all(StufeTokens.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon),
                    const SizedBox(height: StufeTokens.sm),
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    Text(
                      sub,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: context.tokens.inkMuted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          card(
            Icons.table_chart_outlined,
            'Tables',
            'Alphabet, sounds, verbs, pronouns',
            Routes.tables,
          ),
          const SizedBox(width: StufeTokens.md),
          card(
            Icons.hearing_outlined,
            'Sound lab',
            'Minimal pairs and spelling',
            Routes.soundLab,
          ),
        ],
      ),
    );
  }
}

/// "My cards · 3" with Practise and Show, once the learner has any.
class _MyCardsRow extends StatelessWidget {
  const _MyCardsRow({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    if (count == 0) {
      return const SizedBox.shrink();
    }
    final cubit = context.read<LibraryCubit>();
    return Padding(
      padding: const EdgeInsets.only(top: StufeTokens.md),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            StufeTokens.lg,
            StufeTokens.xs,
            StufeTokens.sm,
            StufeTokens.xs,
          ),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                nb('My cards · $count'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Wrap(
                children: [
                  TextButton(
                    onPressed: () => cubit.setFilter(
                      const LibraryFilter(topicId: myCardsTopicId),
                    ),
                    child: const Text('Show'),
                  ),
                  TextButton(
                    onPressed: () => context.push(
                      Routes.session(kind: 'topic', topic: myCardsTopicId),
                    ),
                    child: const Text('Practise'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField({required this.initial});
  final String initial;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void didUpdateWidget(_SearchField old) {
    super.didUpdateWidget(old);
    if (widget.initial != _controller.text) {
      _controller.text = widget.initial;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        hintText: 'Search German or English',
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close),
                onPressed: () {
                  _controller.clear();
                  context.read<LibraryCubit>().setQuery('');
                  setState(() {});
                },
              ),
      ),
      onChanged: (q) {
        context.read<LibraryCubit>().setQuery(q);
        setState(() {});
      },
    );
  }
}

/// Active filters as removable chips, plus a "Filters" button.
class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.filter});
  final LibraryFilter filter;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LibraryCubit>();
    final c = context.read<CurriculumStore>().current;
    final topicTitle = switch (filter.topicId) {
      null => null,
      myCardsTopicId => 'My cards',
      final id => c.topic(id)?.title,
    };
    final lesson = filter.lessonId == null
        ? null
        : c.course.lessons.where((l) => l.id == filter.lessonId).firstOrNull;
    return Wrap(
      spacing: StufeTokens.sm,
      runSpacing: StufeTokens.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ActionChip(
          avatar: const Icon(Icons.tune, size: 18),
          label: const Text('Filters'),
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            builder: (_) =>
                BlocProvider.value(value: cubit, child: const _FilterSheet()),
          ),
        ),
        if (lesson != null)
          InputChip(
            label: Text(lesson.title),
            onDeleted: () =>
                cubit.setFilter(filter.copyWith(lessonId: () => null)),
          ),
        if (topicTitle != null)
          InputChip(
            label: Text(topicTitle),
            onDeleted: () =>
                cubit.setFilter(filter.copyWith(topicId: () => null)),
          ),
        if (filter.kind case final k?)
          InputChip(
            label: Text(k.label),
            onDeleted: () => cubit.setFilter(filter.copyWith(kind: () => null)),
          ),
        if (filter.gender case final g?)
          InputChip(
            label: Text(g.label),
            onDeleted: () =>
                cubit.setFilter(filter.copyWith(gender: () => null)),
          ),
        if (filter.state case final s?)
          InputChip(
            label: Text(s.label),
            onDeleted: () =>
                cubit.setFilter(filter.copyWith(state: () => null)),
          ),
      ],
    );
  }
}

class _FilterSheet extends StatelessWidget {
  const _FilterSheet();

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final c = context.read<CurriculumStore>().current;
    return BlocBuilder<LibraryCubit, LibraryState>(
      builder: (context, state) {
        final f = state.filter;
        final cubit = context.read<LibraryCubit>();
        Widget group<T>(
          String title,
          List<T> values,
          T? selected,
          String Function(T) label,
          LibraryFilter Function(T?) set,
        ) => Padding(
          padding: const EdgeInsets.only(bottom: StufeTokens.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: tt.labelSmall),
              const SizedBox(height: StufeTokens.xs),
              Wrap(
                spacing: StufeTokens.sm,
                runSpacing: StufeTokens.xs,
                children: [
                  for (final v in values)
                    ChoiceChip(
                      label: Text(label(v)),
                      selected: v == selected,
                      onSelected: (on) => cubit.setFilter(set(on ? v : null)),
                    ),
                ],
              ),
            ],
          ),
        );
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              StufeTokens.lg,
              0,
              StufeTokens.lg,
              StufeTokens.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (c.course.lessons.length > 1)
                  group(
                    'Lesson',
                    c.course.lessons.map((l) => l.id).toList(),
                    f.lessonId,
                    (id) =>
                        c.course.lessons.firstWhere((l) => l.id == id).title,
                    (v) => f.copyWith(lessonId: () => v),
                  ),
                group(
                  'Topic',
                  [
                    if (c.itemsInTopic(myCardsTopicId).isNotEmpty)
                      myCardsTopicId,
                    ...c.topics.map((t) => t.id),
                  ],
                  f.topicId,
                  (id) =>
                      id == myCardsTopicId ? 'My cards' : c.topic(id)!.title,
                  (v) => f.copyWith(topicId: () => v),
                ),
                group(
                  'Kind',
                  WordKind.values,
                  f.kind,
                  (k) => k.label,
                  (v) => f.copyWith(kind: () => v),
                ),
                group(
                  'Gender',
                  GenderFilter.values,
                  f.gender,
                  (g) => g.label,
                  (v) => f.copyWith(gender: () => v),
                ),
                group(
                  'Study state',
                  StudyStateFilter.values,
                  f.state,
                  (s) => s.label,
                  (v) => f.copyWith(state: () => v),
                ),
                OverflowBar(
                  alignment: MainAxisAlignment.spaceBetween,
                  overflowAlignment: OverflowBarAlignment.end,
                  spacing: StufeTokens.sm,
                  children: [
                    TextButton(
                      onPressed: () =>
                          cubit.setFilter(LibraryFilter(query: f.query)),
                      child: const Text('Clear filters'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(nb('Show ${state.entries.length}')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile(this.entry);
  final LibraryEntry entry;

  @override
  Widget build(BuildContext context) {
    final item = entry.item;
    final t = context.tokens;
    final Widget leading = switch (item) {
      Noun(:final gender, :final isPluralOnly) => GenderBadge(
        gender: gender,
        plural: isPluralOnly,
      ),
      Verb() => Icon(Icons.bolt_outlined, color: t.inkMuted),
      PronounItem() => Icon(Icons.person_outline, color: t.inkMuted),
      Phrase() ||
      Chunk() ||
      FreeCard() => Icon(Icons.chat_bubble_outline, color: t.inkMuted),
      // Words carry a part of speech: an eyebrow tag instead of the icon.
      Word(:final pos) => Text(
        _posTag(pos),
        style: Theme.of(context).textTheme.labelSmall,
      ),
      _ => Icon(Icons.text_fields, color: t.inkMuted),
    };
    final cards = entry.cards;
    final status = cards.isEmpty
        ? null
        : cards.any((c) => c.isLeech)
        ? (Icons.warning_amber_rounded, t.almost, 'leech')
        : cards.every((c) => c.suspended)
        ? (Icons.pause_circle_outline, t.inkMuted, 'paused')
        : cards.every((c) => c.suspended || c.isMastered)
        ? (Icons.verified_outlined, t.correct, 'mastered')
        : (Icons.school_outlined, t.inkMuted, 'learning');
    final title = switch (item) {
      Noun(:final lemma) => lemma,
      _ => item.display,
    };
    return ListTile(
      leading: SizedBox(
        width: GenderBadge.slotWidth(context),
        child: FittedBox(fit: BoxFit.scaleDown, child: leading),
      ),
      title: GermanText(title, role: GermanRole.lemma),
      subtitle: Text(
        item.english,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: t.inkMuted),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: status == null
          ? null
          : Tooltip(
              message: status.$3,
              child: Icon(status.$1, color: status.$2, size: 20),
            ),
      onTap: () => context.push(Routes.word(item.id)),
    );
  }
}

/// Short part-of-speech tags for the Library rows.
String _posTag(WordPos pos) => switch (pos) {
  WordPos.adjective => S.posAdjective,
  WordPos.adverb => S.posAdverb,
  WordPos.number => S.posNumber,
  WordPos.pronoun => S.posPronoun,
  WordPos.function => S.posFunction,
  WordPos.interjection => S.posInterjection,
};
