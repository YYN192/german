import 'package:equatable/equatable.dart';

/// What happened to a piece of text when comparing the learner's answer
/// with the expected one.
enum DiffOp {
  /// Present in both.
  equal,

  /// In the expected answer but missing from the learner's answer.
  missing,

  /// Typed by the learner but not in the expected answer.
  extra,
}

final class DiffSegment extends Equatable {
  const DiffSegment(this.op, this.text);
  final DiffOp op;
  final String text;

  @override
  List<Object?> get props => [op, text];

  @override
  String toString() => '${op.name}("$text")';
}

/// Character-level diff (LCS) of [actual] against [expected].
List<DiffSegment> diffChars(String expected, String actual) {
  return _diff(expected.split(''), actual.split(''), joiner: '');
}

/// Word-level diff (LCS over whitespace-separated tokens).
List<DiffSegment> diffWords(String expected, String actual) {
  List<String> split(String s) =>
      s.trim().isEmpty ? const [] : s.trim().split(RegExp(r'\s+'));
  return _diff(split(expected), split(actual), joiner: ' ');
}

List<DiffSegment> _diff(
  List<String> a,
  List<String> b, {
  required String joiner,
}) {
  final n = a.length;
  final m = b.length;
  final lcs = List.generate(n + 1, (_) => List<int>.filled(m + 1, 0));
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      if (a[i] == b[j]) {
        lcs[i][j] = lcs[i + 1][j + 1] + 1;
      } else {
        final down = lcs[i + 1][j];
        final right = lcs[i][j + 1];
        lcs[i][j] = down >= right ? down : right;
      }
    }
  }
  final raw = <DiffSegment>[];
  var i = 0;
  var j = 0;
  while (i < n && j < m) {
    if (a[i] == b[j]) {
      raw.add(DiffSegment(DiffOp.equal, a[i]));
      i++;
      j++;
    } else if (lcs[i + 1][j] >= lcs[i][j + 1]) {
      raw.add(DiffSegment(DiffOp.missing, a[i]));
      i++;
    } else {
      raw.add(DiffSegment(DiffOp.extra, b[j]));
      j++;
    }
  }
  while (i < n) {
    raw.add(DiffSegment(DiffOp.missing, a[i]));
    i++;
  }
  while (j < m) {
    raw.add(DiffSegment(DiffOp.extra, b[j]));
    j++;
  }
  // Merge neighbouring segments with the same op.
  final merged = <DiffSegment>[];
  for (final seg in raw) {
    if (merged.isNotEmpty && merged.last.op == seg.op) {
      final last = merged.removeLast();
      merged.add(DiffSegment(seg.op, '${last.text}$joiner${seg.text}'));
    } else {
      merged.add(seg);
    }
  }
  return merged;
}

/// Segments describing the expected answer only (equal + missing), for
/// rendering the correct form with the learner's gaps highlighted.
List<DiffSegment> expectedView(List<DiffSegment> diff) =>
    diff.where((s) => s.op != DiffOp.extra).toList();

/// Segments describing the learner's answer only (equal + extra).
List<DiffSegment> actualView(List<DiffSegment> diff) =>
    diff.where((s) => s.op != DiffOp.missing).toList();
