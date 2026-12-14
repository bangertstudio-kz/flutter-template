import 'package:app/di/app_container_factory.dart';
import 'package:app/di/optional.dart';
import 'package:app/di/uncaught_errors.dart';
import 'package:app/env/app_env.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_logger/kit_logger.dart';
import 'package:material_ui/material_ui.dart' show Locale, ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('optional', () {
    test('logs and reports a failing step, and returns null', () async {
      final logger = MockLogger();
      final crash = MockCrashReporter();
      final error = StateError('firebase down');
      final result = await optional<bool>(
        'firebase',
        () => throw error,
        logger: logger,
        crash: crash,
      );
      expect(result, isNull);
      expect(logger.entries.single.level, LogLevel.error);
      expect(crash.errors, [error]);
    });

    test('returns the result of a step that succeeds', () async {
      expect(await optional('x', () => true, logger: MockLogger()), isTrue);
    });
  });

  group('AppContainerFactory', () {
    test('restores the saved theme and language', () async {
      SharedPreferences.setMockInitialValues({
        'flutter.kit_theme_mode.mode': 'dark',
        'flutter.kit_locale.locale': 'en',
      });
      FlutterSecureStorage.setMockInitialValues({});
      final c = await AppContainerFactory(
        const AppEnv(),
        // Desktop keeps store plugins (no channels in tests) out.
        platform: TargetPlatform.macOS,
        logger: MockLogger(),
        catchUncaught: false,
      ).create();
      expect(c.themeMode.value, ThemeMode.dark);
      expect(c.locale.value, const Locale('en'));
    });
  });

  test('uncaught errors are recorded as fatal', () {
    final crash = MockCrashReporter();
    final onError = FlutterError.onError;
    final onPlatformError = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = onError;
      PlatformDispatcher.instance.onError = onPlatformError;
    });
    reportUncaughtErrors(crash);
    reportZoneError('zone', StackTrace.current);
    PlatformDispatcher.instance.onError!('engine', StackTrace.current);
    expect(crash.fatalErrors, ['zone', 'engine']);
  });
}
