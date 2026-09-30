import 'dart:math' as math;

/// Optimal-string-alignment Damerau–Levenshtein distance: insertions,
/// deletions, substitutions and adjacent transpositions each cost 1.
int damerauLevenshtein(String a, String b) {
  if (a == b) {
    return 0;
  }
  if (a.isEmpty) {
    return b.length;
  }
  if (b.isEmpty) {
    return a.length;
  }
  final n = a.length;
  final m = b.length;
  final d = List.generate(n + 1, (_) => List<int>.filled(m + 1, 0));
  for (var i = 0; i <= n; i++) {
    d[i][0] = i;
  }
  for (var j = 0; j <= m; j++) {
    d[0][j] = j;
  }
  for (var i = 1; i <= n; i++) {
    for (var j = 1; j <= m; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      var v = math.min(
        math.min(d[i - 1][j] + 1, d[i][j - 1] + 1),
        d[i - 1][j - 1] + cost,
      );
      if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1]) {
        v = math.min(v, d[i - 2][j - 2] + 1);
      }
      d[i][j] = v;
    }
  }
  return d[n][m];
}

/// The half-open range `[start, end)` of [expected] that differs from
/// [actual], found by trimming the common prefix and suffix. For a single
/// edit this is exactly the edited character(s); for a character missing
/// from [actual] it is that character; for an extra character typed in
/// [actual] it is an empty range at the insertion point.
({int start, int end}) differingRegion(String expected, String actual) {
  var prefix = 0;
  final maxPrefix = math.min(expected.length, actual.length);
  while (prefix < maxPrefix && expected[prefix] == actual[prefix]) {
    prefix++;
  }
  var suffix = 0;
  while (suffix < expected.length - prefix &&
      suffix < actual.length - prefix &&
      expected[expected.length - 1 - suffix] ==
          actual[actual.length - 1 - suffix]) {
    suffix++;
  }
  return (start: prefix, end: expected.length - suffix);
}

/// Whether the edit between [expected] and [actual] touches the protected
/// range `[protectedStart, protectedEnd)` of [expected].
bool editTouches(
  String expected,
  String actual,
  int protectedStart,
  int protectedEnd,
) {
  final region = differingRegion(expected, actual);
  // An insertion is an empty range: treat it as touching the characters on
  // both sides of the insertion point.
  final isInsertion = region.start == region.end;
  final start = isInsertion ? math.max(0, region.start - 1) : region.start;
  final end = isInsertion
      ? math.min(expected.length, region.end + 1)
      : region.end;
  return start < protectedEnd && end > protectedStart;
}
