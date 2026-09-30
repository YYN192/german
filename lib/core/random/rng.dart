import 'dart:math' as math;

/// Seedable randomness. Domain code never constructs `Random()` directly,
/// so tests can make every generator deterministic.
class Rng {
  Rng([int? seed]) : _random = math.Random(seed);

  final math.Random _random;

  int nextInt(int max) => _random.nextInt(max);

  double nextDouble() => _random.nextDouble();

  bool nextBool() => _random.nextBool();

  /// Inclusive range.
  int between(int min, int max) => min + _random.nextInt(max - min + 1);

  T pick<T>(List<T> items) {
    if (items.isEmpty) {
      throw ArgumentError('Cannot pick from an empty list');
    }
    return items[_random.nextInt(items.length)];
  }

  /// Returns a shuffled copy.
  List<T> shuffled<T>(Iterable<T> items) {
    final list = items.toList();
    for (var i = list.length - 1; i > 0; i--) {
      final j = _random.nextInt(i + 1);
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
    return list;
  }

  /// Picks up to [count] distinct elements.
  List<T> sample<T>(Iterable<T> items, int count) {
    final list = shuffled(items);
    return list.take(count).toList();
  }

  /// Picks by weight; weights must be non-negative and not all zero.
  T weighted<T>(List<T> items, List<double> weights) {
    assert(items.length == weights.length, 'items and weights differ');
    final total = weights.fold<double>(0, (a, b) => a + b);
    if (total <= 0) {
      return pick(items);
    }
    var r = _random.nextDouble() * total;
    for (var i = 0; i < items.length; i++) {
      r -= weights[i];
      if (r <= 0) {
        return items[i];
      }
    }
    return items.last;
  }

  /// Exposes a `dart:math` Random for libraries that need one.
  math.Random get asMathRandom => _random;
}
