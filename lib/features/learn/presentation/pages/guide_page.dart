// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:stufe/app/di.dart';
import 'package:stufe/core/time/clock.dart';
import 'package:stufe/features/content/domain/curriculum_store.dart';
import 'package:stufe/features/learn/presentation/widgets/guide_sheet.dart';
import 'package:stufe/features/srs/domain/repositories/study_repository.dart';

/// A topic's guide, full screen. Opening it unlocks the topic's gender
/// rules (§4.2).
class GuidePage extends StatefulWidget {
  const GuidePage({required this.topicId, super.key});
  final String topicId;

  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage> {
  @override
  void initState() {
    super.initState();
    sl<StudyRepository>().markGuideOpened(widget.topicId, sl<Clock>().nowUtc());
  }

  @override
  Widget build(BuildContext context) {
    final curriculum = sl<CurriculumStore>().current;
    final topic = curriculum.topic(widget.topicId);
    return Scaffold(
      appBar: AppBar(title: Text(topic?.title ?? 'Guide')),
      body: SafeArea(
        child: GuidePager(
          topicId: widget.topicId,
          curriculum: curriculum,
          onFinished: () => context.pop(),
        ),
      ),
    );
  }
}
