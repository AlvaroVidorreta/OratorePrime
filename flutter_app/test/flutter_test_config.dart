import 'dart:async';
import 'package:flutter_test/flutter_test.dart';

/// Global test configuration for Flutter tests
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // Set up global test configuration
  setUpAll(() {
    // Configure test environment
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  // Run the tests
  await testMain();
}