import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Saves each screenshot the integration test takes to
/// `build/screenshots/<name>.png` (integration_test/grammar_views_test.dart).
Future<void> main() => integrationDriver(
  onScreenshot: (name, image, [args]) async {
    File('build/screenshots/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(image);
    return true;
  },
);
