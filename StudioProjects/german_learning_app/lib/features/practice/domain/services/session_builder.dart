import 'package:stufe/core/random/rng.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';
import 'package:stufe/features/practice/domain/entities/session_entry.dart';
import 'package:stufe/features/srs/domain/services/facet_unlocker.dart';

/// Picks new items in course order: the earliest incomplete topic first
/// (§4.5 step 2), or only the given topic.
List<ContentItem> selectNewItems(
  Curriculum curriculum, {
  required Set<String> introduced,
  required int count,
  String? topicId,
}) {
  if (count <= 0) {
    return const [];
  }
  final topics = topicId == null
      ? curriculum.topics.map((t) => t.id)
      : [topicId];
  final picked = <ContentItem>[];
  final ids = <String>{};
  for (final t in topics) {
    for (final item in curriculum.itemsInTopic(t)) {
      if (picked.length == count) {
        return picked;
      }
      if (FacetUnlocker.needsIntroduction(item) &&
          !introduced.contains(item.id) &&
          ids.add(item.id)) {
        picked.add(item);
      }
    }
  }
  return picked;
}

/// Builds a session queue (§4.5).
final class SessionBuilder {
  const SessionBuilder({
    this.maxSameTopic = 2,
    this.maxSameType = 3,
    this.siblingGap = 5,
    this.setSize = 5,
  });

  /// At most this many consecutive exercises from one topic.
  final int maxSameTopic;

  /// At most this many consecutive exercises of one type.
  final int maxSameType;

  /// Two facets of one item are never closer than this.
  final int siblingGap;

  /// New items come in sets of this size (§4.3).
  final int setSize;

  /// [due] is sorted by due date. Topic sessions are [blocked]: no
  /// interleaving (R8), but siblings are still buried.
  List<SessionEntry> build({
    required List<CardEntry> due,
    required List<String> newItemIds,
    required int maxReviews,
    required Rng rng,
    bool blocked = false,
    List<SessionEntry> extras = const [],
  }) {
    final reviews = due.take(maxReviews).toList();
    final ordered = blocked
        ? arrange(reviews, rng, interleave: false)
        : arrange(rng.shuffled(reviews), rng, interleave: true);
    final sets = <List<SessionEntry>>[
      for (var i = 0; i < newItemIds.length; i += setSize)
        introSet(
          newItemIds.sublist(
            i,
            i + setSize > newItemIds.length ? newItemIds.length : i + setSize,
          ),
        ),
    ];
    final queue = spaceRetrievals(_distribute(ordered, sets));
    return [...queue, ...extras];
  }

  /// A set of new items: each intro is followed by its first retrieval
  /// after 2–3 other items, never right away (§4.3). For five items:
  /// I1 I2 I3 R1 I4 R2 I5 R3 R4 R5.
  List<SessionEntry> introSet(List<String> ids) {
    final out = <SessionEntry>[];
    final pending = <String>[];
    void releaseReady() {
      if (pending.isEmpty) {
        return;
      }
      final introAt = out.lastIndexWhere(
        (e) => e is IntroEntry && e.itemId == pending.first,
      );
      if (out.length - introAt - 1 >= 2) {
        out.add(FirstRetrievalEntry(pending.removeAt(0)));
      }
    }

    for (final id in ids) {
      out.add(IntroEntry(id));
      pending.add(id);
      releaseReady();
    }
    while (pending.isNotEmpty) {
      out.add(FirstRetrievalEntry(pending.removeAt(0)));
    }
    return out;
  }

  /// Moves any first retrieval that sits fewer than 2 entries after its
  /// intro further back, when the queue allows it.
  List<SessionEntry> spaceRetrievals(List<SessionEntry> queue) {
    final out = [...queue];
    for (var i = 0; i < out.length; i++) {
      final e = out[i];
      if (e is! FirstRetrievalEntry) {
        continue;
      }
      final introAt = out.indexWhere(
        (x) => x is IntroEntry && x.itemId == e.itemId,
      );
      if (introAt < 0) {
        continue;
      }
      final target = introAt + 3;
      if (i < target && target < out.length) {
        out
          ..removeAt(i)
          ..insert(target, e);
        i--;
      }
    }
    return out;
  }

  List<SessionEntry> _distribute(
    List<SessionEntry> reviews,
    List<List<SessionEntry>> sets,
  ) {
    if (sets.isEmpty) {
      return reviews;
    }
    if (reviews.isEmpty) {
      return [for (final s in sets) ...s];
    }
    final out = <SessionEntry>[];
    final step = reviews.length / (sets.length + 1);
    var next = 0;
    for (var i = 0; i < reviews.length; i++) {
      out.add(reviews[i]);
      while (next < sets.length && i + 1 >= (step * (next + 1)).round()) {
        out.addAll(sets[next]);
        next++;
      }
    }
    while (next < sets.length) {
      out.addAll(sets[next++]);
    }
    return out;
  }

  /// Greedy arrangement: the earliest entry that breaks no constraint;
  /// constraints are relaxed (topic, then type, then siblings) only when
  /// nothing fits.
  List<SessionEntry> arrange(
    List<CardEntry> entries,
    Rng rng, {
    required bool interleave,
  }) {
    final remaining = [...entries];
    final out = <CardEntry>[];
    bool topicOk(CardEntry e) {
      if (!interleave || e.topicId == null || out.length < maxSameTopic) {
        return true;
      }
      return out
          .sublist(out.length - maxSameTopic)
          .any((o) => o.topicId != e.topicId);
    }

    bool typeOk(CardEntry e) {
      if (!interleave || e.plan == null || out.length < maxSameType) {
        return true;
      }
      return out
          .sublist(out.length - maxSameType)
          .any((o) => o.plan?.type != e.plan!.type);
    }

    bool siblingOk(CardEntry e) {
      final from = out.length - (siblingGap - 1);
      for (var i = from < 0 ? 0 : from; i < out.length; i++) {
        if (out[i].itemId == e.itemId) {
          return false;
        }
      }
      return true;
    }

    final levels = <bool Function(CardEntry)>[
      (e) => topicOk(e) && typeOk(e) && siblingOk(e),
      (e) => typeOk(e) && siblingOk(e),
      siblingOk,
      (e) => true,
    ];
    bool hasPendingSibling(CardEntry e) =>
        remaining.where((r) => r.itemId == e.itemId).length > 1;
    while (remaining.isNotEmpty) {
      var picked = -1;
      for (final ok in levels) {
        // Items with a sibling still waiting go first, so the sibling can
        // be buried far enough back.
        picked = remaining.indexWhere((e) => ok(e) && hasPendingSibling(e));
        if (picked < 0) {
          picked = remaining.indexWhere(ok);
        }
        if (picked >= 0) {
          break;
        }
      }
      out.add(remaining.removeAt(picked));
    }
    return out;
  }
}
