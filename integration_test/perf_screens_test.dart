import 'dart:developer';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:drift/native.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:stufe/db/app_database.dart';
import 'package:stufe/features/content/data/datasources/asset_content_datasource.dart';

import '../test/helpers/fakes.dart';
import '../test/helpers/one_year_seed.dart';
import '../test/helpers/screen_scenario.dart';

/// Per-screen benchmark on a device, in profile mode, with one year of data:
/// how long from a tap until the screen's content is on the display.
///
///   python3 tool/perf_screens.py DEVICE_ID      (5 runs, medians)
///
/// For each step it takes the time before the tap, then polls between
/// frames until the content is built (no loading spinner). The engine's
/// own FrameTiming for the frame that first contained it gives the
/// moment that frame was rasterised: "visible" = that minus the tap.
/// "settled" is the end of the last frame the step caused (transitions).
/// The touch → Dart input latency of a real finger is not included.
///
/// Uses its own database file in the temp directory.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized()
    // Only the frames the app itself requests, as in normal use: with this
    // policy `pump` just waits and never forces a frame.
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.benchmarkLive;

  testWidgets('every screen, tap to content, at 1-year scale', (tester) async {
    final app = (await tester.runAsync(() async {
      final file = File('${(await getTemporaryDirectory()).path}/perf.db');
      if (file.existsSync()) {
        file.deleteSync();
      }
      return setUpApp(
        now: oneYearNow,
        content: AssetContentDataSource(),
        database: AppDatabase(NativeDatabase.createInBackground(file)),
      );
    }))!;
    await tester.runAsync(() => seedOneYear(app.db));

    final frames = <FrameTiming>[];
    SchedulerBinding.instance.addTimingsCallback(frames.addAll);
    final marks = <_Mark>[];

    await runScreenScenario(
      tester,
      measure: (name, act, ready) async {
        await _quiet(tester);
        final tap = Timeline.now;
        await act();
        var before = tap;
        while (true) {
          final now = Timeline.now;
          if (ready()) {
            await _quiet(tester);
            marks.add(_Mark(name, tap, before, now, Timeline.now));
            return;
          }
          if (now - tap > 15 * Duration.microsecondsPerSecond) {
            fail('$name: no content after 15 s');
          }
          before = now;
          await tester.pump(const Duration(milliseconds: 2));
        }
      },
    );
    // Timings arrive in batches; wait for the last ones.
    await tester.pump(const Duration(seconds: 2));
    SchedulerBinding.instance.removeTimingsCallback(frames.addAll);

    final hz = PlatformDispatcher.instance.views.first.display.refreshRate;
    final budget = Duration.microsecondsPerSecond / hz;
    binding.reportData = {
      'refresh_rate_hz': hz,
      'steps': [for (final m in marks) m.summarise(frames, budget)],
    };
  });
}

/// Waits until no frame is scheduled and nothing animates for 250 ms.
Future<void> _quiet(WidgetTester tester) async {
  final scheduler = SchedulerBinding.instance;
  var idle = 0;
  for (var i = 0; i < 500 && idle < 25; i++) {
    await tester.pump(const Duration(milliseconds: 10));
    final busy =
        scheduler.hasScheduledFrame || scheduler.transientCallbackCount > 0;
    idle = busy ? 0 : idle + 1;
  }
}

/// Timeline.now (µs) before the tap, at the last check without content, at
/// the first check with it, and once the step was quiet again. FrameTiming
/// uses the same monotonic clock.
class _Mark {
  _Mark(this.name, this.tap, this.before, this.found, this.end);

  final String name;
  final int tap;
  final int before;
  final int found;
  final int end;

  Map<String, Object?> summarise(List<FrameTiming> frames, double budget) {
    int at(FrameTiming f, FramePhase p) => f.timestampInMicroseconds(p);
    double ms(num us) => us / 1000;
    final step = [
      for (final f in frames)
        if (at(f, FramePhase.buildFinish) > tap &&
            at(f, FramePhase.buildFinish) <= end)
          f,
    ];
    // The frame whose build first contained the content.
    final content = step
        .where(
          (f) =>
              at(f, FramePhase.buildFinish) > before &&
              at(f, FramePhase.buildFinish) <= found,
        )
        .firstOrNull;
    return {
      'name': name,
      'visible_ms': content == null
          ? null
          : ms(at(content, FramePhase.rasterFinish) - tap),
      'built_ms': ms(found - tap),
      'settled_ms': step.isEmpty
          ? null
          : ms(at(step.last, FramePhase.rasterFinish) - tap),
      'frames': step.length,
      'over_budget': step
          .where(
            (f) =>
                f.buildDuration.inMicroseconds > budget ||
                f.rasterDuration.inMicroseconds > budget,
          )
          .length,
      'worst_build_ms': step.isEmpty
          ? null
          : ms(
              step.map((f) => f.buildDuration.inMicroseconds).reduce(math.max),
            ),
      'worst_raster_ms': step.isEmpty
          ? null
          : ms(
              step.map((f) => f.rasterDuration.inMicroseconds).reduce(math.max),
            ),
    };
  }
}
