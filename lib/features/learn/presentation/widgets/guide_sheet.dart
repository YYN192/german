// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';

import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/learn/presentation/widgets/guide_card_view.dart';

/// Swipeable guide cards with page dots (used full-screen and as the
/// feedback panel's "Rule" sheet).
class GuidePager extends StatefulWidget {
  const GuidePager({
    required this.topicId,
    required this.curriculum,
    this.initialPage = 0,
    this.onFinished,
    super.key,
  });

  final String topicId;
  final Curriculum curriculum;
  final int initialPage;

  /// Called when the learner moves past the last card.
  final VoidCallback? onFinished;

  @override
  State<GuidePager> createState() => _GuidePagerState();
}

class _GuidePagerState extends State<GuidePager> {
  late final _controller = PageController(initialPage: widget.initialPage);
  late int _page = widget.initialPage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final guide = widget.curriculum.guideFor(widget.topicId);
    if (guide == null) {
      return const SizedBox.shrink();
    }
    final t = context.tokens;
    final cards = guide.cards;
    final duration = MediaQuery.of(context).disableAnimations
        ? const Duration(milliseconds: 1)
        : StufeTokens.slow;
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _controller,
            itemCount: cards.length,
            onPageChanged: (p) => setState(() => _page = p),
            itemBuilder: (context, i) => Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: StufeTokens.sessionMaxWidth,
                ),
                child: GuideCardView(
                  card: cards[i],
                  curriculum: widget.curriculum,
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(StufeTokens.md),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Previous card',
                onPressed: _page == 0
                    ? null
                    : () => _controller.previousPage(
                        duration: duration,
                        curve: StufeTokens.easeOut,
                      ),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Semantics(
                  label: 'Card ${_page + 1} of ${cards.length}',
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < cards.length; i++)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == _page ? t.ink : t.rule,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (_page < cards.length - 1)
                IconButton(
                  tooltip: 'Next card',
                  onPressed: () => _controller.nextPage(
                    duration: duration,
                    curve: StufeTokens.easeOut,
                  ),
                  icon: const Icon(Icons.chevron_right),
                )
              else if (widget.onFinished != null)
                FilledButton(
                  onPressed: widget.onFinished,
                  child: const Text('Done'),
                )
              else
                const SizedBox(width: 48),
            ],
          ),
        ),
      ],
    );
  }
}

/// Opens a topic's guide in a bottom sheet (the "Rule" link, §3.3).
Future<void> showGuideSheet(
  BuildContext context, {
  required String topicId,
  required Curriculum curriculum,
}) {
  final guide = curriculum.guideFor(topicId);
  // Start past the try-first card: the learner wants the rule now.
  final start = guide != null && guide.cards.length > 1 ? 1 : 0;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: GuidePager(
        topicId: topicId,
        curriculum: curriculum,
        initialPage: start,
      ),
    ),
  );
}
