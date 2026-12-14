import 'package:app/bootstrap.dart';
import 'package:app/di/app_container.dart';
import 'package:app/env/app_env.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode, Locale;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_logger/kit_logger.dart';

void main() {
  test(
    'optional() swallows a throw, logs it, records the crash, returns normally',
    () async {
      final logger = MockAppLogger();
      final crash = MockCrash();
      final err = StateError('firebase down');
      await optional('firebase', () => throw err, logger: logger, crash: crash);
      expect(logger.entries.single.level, 'error');
      expect(crash.errors, [err]);
    },
  );

  test('optional() returns the step result when it succeeds', () async {
    final ok = await optional('x', () => true, logger: MockAppLogger());
    expect(ok, isTrue);
  });

  test('initServices restores the saved theme and language and keeps going past failing steps', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({
      'flutter.kit_theme_mode.mode': 'dark',
      'flutter.kit_locale.locale': 'en',
    });
    FlutterSecureStorage.setMockInitialValues({});
    final logger = MockAppLogger();
    // isMobile: false keeps store plugins (no channels in tests) out.
    final c = await buildAppContainer(
      const AppEnv(),
      isMobile: false,
      logger: logger,
    );
    await initServices(c);
    expect(c.themeMode.value, ThemeMode.dark);
    expect(c.locale.value, const Locale('en'));
  });

  test(
    'a malformed URL define does not stop the container from building',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      final c = await buildAppContainer(
        const AppEnv(
          llmApiKey: 'k',
          llmBaseUrl: 'http://[bad',
          llmLocalModelUrl: 'http://[bad',
        ),
        isMobile: true,
        logger: MockAppLogger(),
      );
      expect(c.llm, isNull);
      expect(c.localLlm, isNull);
    },
  );
}
