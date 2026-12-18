import 'package:integration_test/integration_test_driver.dart';

/// Runs the end-to-end test on a simulator or phone:
///
///   flutter drive --driver=test_driver/integration_test.dart \
///     --target=integration_test/app_flow_test.dart
Future<void> main() => integrationDriver();
