import 'dart:convert';
import 'dart:io';

/// One shared fixture of `test/fixtures/tutor/` (read by the Dart tests
/// and the Deno tests of the `tutor-chat` function).
typedef TutorFixture = ({String name, Map<String, Object?> json});

/// The fixtures in [dir] (relative to `test/fixtures/tutor/`), by name.
List<TutorFixture> tutorFixtures(String dir) {
  final files =
      Directory('test/fixtures/tutor/$dir')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  return [
    for (final f in files)
      (
        name: f.uri.pathSegments.last,
        json: jsonDecode(f.readAsStringSync()) as Map<String, Object?>,
      ),
  ];
}
