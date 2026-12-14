import 'package:app/di/app_container.dart';
import 'package:app/env/app_env.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_analytics/kit_analytics.dart';
import 'package:kit_logger/kit_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  test(
    'empty env builds a container with only log-backed providers, no errors',
    () async {
      final logger = MockAppLogger();
      final c = await buildAppContainer(
        const AppEnv(),
        isMobile: true,
        logger: logger,
      );
      final analytics = c.analytics as MultiAnalytics;
      expect(analytics.children, everyElement(isA<LoggerAnalytics>()));
      expect(logger.entries.where((e) => e.level == 'error'), isEmpty);
    },
  );
}
