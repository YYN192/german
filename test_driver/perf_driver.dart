import 'package:flutter_driver/flutter_driver.dart' as driver;
import 'package:integration_test/integration_test_driver.dart';

/// Writes `build/<key>.timeline_summary.json` for each traced action.
Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    if (data == null) {
      return;
    }
    for (final key in data.keys) {
      final timeline = driver.Timeline.fromJson(
        data[key]! as Map<String, dynamic>,
      );
      await driver.TimelineSummary.summarize(timeline)
          .writeTimelineToFile(key, pretty: true, includeSummary: true);
    }
  },
);
