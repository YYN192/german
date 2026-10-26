# Measurement: commands, metrics, thresholds

Every number goes into `docs/PERF_LOG.md` with: date, commit, device (model +
Android version, or "emulator <AVD>"), build mode, metric, value (median of 3+
runs), and a one-line note. Use this row shape so logs stay comparable:

```
| 2026-10-01 | a1b2c3d | Xiaomi 17 / Android 16 | profile | TTID cold | 1.21 s | median of 5, after Isolate.run content parse |
```

## Devices

```bash
adb devices -l                                  # physical phone listed? prefer it
~/Library/Android/sdk/emulator/emulator -list-avds
flutter emulators --launch <avd_id>
```

An emulator is fine for correctness, size and relative comparisons (before vs
after on the same AVD). Absolute frame and startup numbers must come from a
physical device; say so in the log when only an emulator was available.

If a Flutter command prints "Waiting for another flutter command to release
the startup lock", another Flutter process (often the IDE's `flutter run` or
daemon) holds the lock. Wait, or ask the user to stop the IDE run. Don't kill
processes you didn't start.

## Startup

```bash
# Flutter-side startup timeline (profile build, exits after first frame).
flutter run --profile --trace-startup -d <device>
cat build/start_up_info.json
#   timeToFirstFrameMicros, timeToFirstFrameRasterizedMicros,
#   timeToFrameworkInitMicros, timeAfterFrameworkInitMicros

# Android-side TTID (includes process start). Run 5x, take the median.
adb shell am force-stop <applicationId>
adb shell am start -S -W <applicationId>/.MainActivity   # read TotalTime
adb logcat -d | grep "Displayed <applicationId>"
```

TTFD (time until the app is usable, e.g. Today's numbers are shown) is not
automatic. If you need it, call `Activity.reportFullyDrawn()` through a method
channel after the first *data* frame (use `WidgetsBinding.instance
.addPostFrameCallback` after the cubit emits its ready state). Logcat then
prints `Fully drawn`.

For deep dives, record a Perfetto system trace (Android Studio profiler →
"Capture System Activities", or the on-device System Tracing app) and read
the "Android App Startups" row.

## Frames (jank)

Interactive: `flutter run --profile`, then DevTools → Performance. Red bars
on the UI graph = Dart/build cost; red on the raster graph = scene cost
(saveLayer, clips, shadows). Turn on "Track widget builds" and "Track
layouts" only while investigating (they add overhead).

Repeatable benchmark (commit this, re-run after every change):

```dart
// integration_test/perf_session_test.dart
final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
testWidgets('session frames', (tester) async {
  // … launch app, navigate to the screen under test …
  await binding.traceAction(() async {
    // … drive the interaction: answer N items, scroll the library, etc. …
  }, reportKey: 'session_timeline');
});
```

```dart
// test_driver/perf_driver.dart
import 'package:flutter_driver/flutter_driver.dart' as driver;
import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    if (data == null) return;
    for (final key in data.keys) {
      final timeline = driver.Timeline.fromJson(
        data[key] as Map<String, dynamic>,
      );
      await driver.TimelineSummary.summarize(timeline)
          .writeTimelineToFile(key, pretty: true, includeSummary: true);
    }
  },
);
```

```bash
# needs dev_dependency: flutter_driver (sdk: flutter)
flutter drive --profile -d <device> \
  --driver=test_driver/perf_driver.dart \
  --target=integration_test/perf_session_test.dart
cat build/session_timeline.timeline_summary.json
```

Read: `average_frame_build_time_millis`,
`90th_percentile_frame_build_time_millis`,
`99th_percentile_frame_build_time_millis`,
`worst_frame_build_time_millis`, `missed_frame_build_budget_count`, and the
same `*_frame_rasterizer_*` keys. Compare 90th/99th percentiles, not only
averages; jank lives in the tail.

## Data-path timing (no device needed)

For load paths (cubit `load()`, use cases, repository queries) write a
benchmark test against an in-memory drift database seeded with a realistic
**one-year** dataset (cards for all content, ~50–150 reviews/day, sessions,
speech attempts). Time with `Stopwatch`, run 5 times, print median. Keep it
out of the default `flutter test` run (tag it, e.g. `@Tags(['benchmark'])`,
and run with `flutter test --tags benchmark`) so the normal suite stays fast.
Numbers from the host VM are for before/after comparison only; confirm the
worst ones on the device with DevTools.

`EXPLAIN QUERY PLAN` for any query on a growing table:

```dart
final plan = await db.customSelect('EXPLAIN QUERY PLAN SELECT …').get();
// look for "SEARCH … USING INDEX", not "SCAN <table>"
```

## Memory

```bash
adb shell dumpsys meminfo <applicationId>     # PSS/RSS totals
```

DevTools → Memory: take a snapshot, navigate to a screen and back 10 times,
snapshot again, diff. Growing instance counts of your own classes (cubits,
states, controllers) = a leak.

## Size

```bash
flutter build apk --release --target-platform android-arm64 --analyze-size
dart devtools --appSizeBase=<path printed by the build>
~/Library/Android/sdk/cmdline-tools/latest/bin/apkanalyzer apk file-size <apk>
unzip -l <apk> | sort -k1 -rn | head -20       # biggest entries
```

## Release checks (run on every release build)

```bash
BT=~/Library/Android/sdk/build-tools/<version>
APK=build/app/outputs/flutter-apk/app-release.apk
$BT/aapt2 dump permissions $APK          # e.g. INTERNET must be absent for offline apps
$BT/aapt2 dump badging $APK | grep -E "package:|sdkVersion|targetSdk"
$BT/zipalign -c -P 16 -v 4 $APK | tail -1   # "Verification successful" = 16 KB aligned
$BT/apksigner verify --print-certs $APK  # which key signed it (debug key = not for Play)
```

## Thresholds cheat sheet

| Metric | Good | Investigate |
|---|---|---|
| Frame build (90th pct) | ≤ 8 ms | > 12 ms |
| Frame raster (90th pct) | ≤ 8 ms | > 12 ms |
| Missed frame budget count in a 20-item session | 0–2 | > 5 |
| Cold TTID, mid-range phone | < 1.5 s | > 2 s |
| Screen load path at 1-year data | < 16 ms main-isolate work | > 50 ms |
| Frozen frame | never | any frame > 700 ms |
