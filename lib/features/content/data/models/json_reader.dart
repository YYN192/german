/// Typed access to decoded JSON with error messages that name the file and
/// item (§8.1: malformed content → ContentFailure with path + id).
final class ContentFormatException implements Exception {
  const ContentFormatException(this.message);
  final String message;

  @override
  String toString() => message;
}

final class JsonReader {
  JsonReader(Object? json, this.context) : map = _asMap(json, context);

  final Map<String, Object?> map;

  /// e.g. `lesson01/nouns.json › noun-kind`.
  final String context;

  static Map<String, Object?> _asMap(Object? json, String context) {
    if (json is Map<String, Object?>) {
      return json;
    }
    throw ContentFormatException('$context: expected a JSON object');
  }

  JsonReader child(String key, [String? label]) =>
      JsonReader(map[key], '$context › ${label ?? key}');

  Never fail(String message) =>
      throw ContentFormatException('$context: $message');

  bool has(String key) => map[key] != null;

  String str(String key) {
    final v = map[key];
    if (v is String && v.isNotEmpty) {
      return v;
    }
    fail('missing or empty "$key"');
  }

  String? strOpt(String key) {
    final v = map[key];
    if (v == null) {
      return null;
    }
    if (v is String) {
      return v;
    }
    fail('"$key" must be a string');
  }

  int integer(String key) {
    final v = map[key];
    if (v is int) {
      return v;
    }
    fail('missing or non-integer "$key"');
  }

  bool boolean(String key, {bool fallback = false}) {
    final v = map[key];
    if (v == null) {
      return fallback;
    }
    if (v is bool) {
      return v;
    }
    fail('"$key" must be true or false');
  }

  List<String> strList(String key, {bool required = false}) {
    final v = map[key];
    if (v == null) {
      if (required) {
        fail('missing "$key"');
      }
      return const [];
    }
    if (v is List<Object?> && v.every((e) => e is String)) {
      return List<String>.unmodifiable(v.cast<String>());
    }
    fail('"$key" must be a list of strings');
  }

  List<int> intList(String key) {
    final v = map[key];
    if (v == null) {
      return const [];
    }
    if (v is List<Object?> && v.every((e) => e is int)) {
      return List<int>.unmodifiable(v.cast<int>());
    }
    fail('"$key" must be a list of integers');
  }

  List<JsonReader> objects(String key, {String Function(int i)? label}) {
    final v = map[key];
    if (v == null) {
      return const [];
    }
    if (v is! List<Object?>) {
      fail('"$key" must be a list');
    }
    return [
      for (var i = 0; i < v.length; i++)
        JsonReader(v[i], '$context › ${label?.call(i) ?? '$key[$i]'}'),
    ];
  }

  T enumValue<T extends Enum>(String key, List<T> values) {
    final name = str(key);
    for (final v in values) {
      if (v.name == name) {
        return v;
      }
    }
    fail('unknown $key "$name" (expected one of ${values.map((v) => v.name)})');
  }

  T? enumOpt<T extends Enum>(String key, List<T> values) =>
      has(key) ? enumValue(key, values) : null;
}
