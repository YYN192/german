import 'package:integration_test/integration_test_driver.dart';

/// Writes the per-screen timings to `build/integration_response_data.json`
/// (integration_test/perf_screens_test.dart, tool/perf_screens.py).
Future<void> main() => integrationDriver();
