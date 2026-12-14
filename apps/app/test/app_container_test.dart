import 'package:app/di/app_container.dart';
import 'package:app/env/app_env.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_analytics/kit_analytics.dart';
import 'package:kit_analytics_amplitude/kit_analytics_amplitude.dart';
import 'package:kit_analytics_appmetrica/kit_analytics_appmetrica.dart';
import 'package:kit_analytics_facebook/kit_analytics_facebook.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_crash_appmetrica/kit_crash_appmetrica.dart';
import 'package:kit_crash_sentry/kit_crash_sentry.dart';
import 'package:kit_http_dio/kit_http_dio.dart';
import 'package:kit_notifications/kit_notifications.dart';
import 'package:kit_share_plus/kit_share_plus.dart';
import 'package:kit_llm_local/kit_llm_local.dart';
import 'package:kit_llm_remote/kit_llm_remote.dart';
import 'package:kit_locale/kit_locale.dart';
import 'package:kit_logger/kit_logger.dart';
import 'package:kit_review/kit_review.dart';
import 'package:kit_theme_mode/kit_theme_mode.dart';
import 'package:kit_purchases/kit_purchases.dart';
import 'package:kit_purchases_apphud/kit_purchases_apphud.dart';
import 'package:kit_purchases_store/kit_purchases_store.dart';
import 'package:kit_push_notification/kit_push_notification.dart';
import 'package:kit_hms_push_notification/kit_hms_push_notification.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _allKeys = AppEnv(
  appmetricaKey: 'k',
  amplitudeKey: 'k',
  facebookEnabled: true,
  sentryDsn: 'https://k@example.com/1',
  apphudKey: 'k',
  googleServerClientId: 'k',
  llmApiKey: 'k',
  llmLocalModelUrl: 'https://example.com/m.gguf',
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  test(
    'empty env: only log-backed providers, skipped adapters warn, no errors',
    () async {
      final logger = MockAppLogger();
      final c = await buildAppContainer(
        const AppEnv(),
        isMobile: true,
        logger: logger,
      );
      expect(
        (c.analytics as MultiAnalytics).children,
        everyElement(isA<LoggerAnalytics>()),
      );
      expect(
        (c.crash as MultiCrash).children,
        everyElement(isA<LoggerCrash>()),
      );
      expect(logger.entries.where((e) => e.level == 'warning'), isNotEmpty);
      expect(logger.entries.where((e) => e.level == 'error'), isEmpty);
      expect(c.push, isA<NoopPush>());
      expect(c.http, isA<DioHttpClient>());
      expect(c.review, isA<ReviewService>());
      expect(c.themeMode, isA<ThemeModeController>());
      expect(c.locale, isA<LocaleController>());
      expect(c.notifications, isA<LocalNotifications>());
      expect(c.share, isA<SystemShareService>());
    },
  );

  test('all keys on mobile: every adapter is wired', () async {
    final c = await buildAppContainer(
      _allKeys,
      isMobile: true,
      logger: MockAppLogger(),
    );
    expect(
      (c.analytics as MultiAnalytics).children.map((a) => a.runtimeType),
      containsAll([AppMetricaAnalytics, AmplitudeAnalytics, FacebookAnalytics]),
    );
    expect(
      (c.crash as MultiCrash).children.map((a) => a.runtimeType),
      containsAll([AppMetricaCrash, SentryCrash]),
    );
  });

  test('all keys off mobile: mobile-only SDKs are not constructed', () async {
    final c = await buildAppContainer(
      _allKeys,
      isMobile: false,
      logger: MockAppLogger(),
    );
    final types = [
      ...(c.analytics as MultiAnalytics).children.map((a) => a.runtimeType),
      ...(c.crash as MultiCrash).children.map((a) => a.runtimeType),
    ];
    expect(types, isNot(contains(AppMetricaAnalytics)));
    expect(types, isNot(contains(FacebookAnalytics)));
    expect(types, isNot(contains(AppMetricaCrash)));
    expect(types, containsAll([AmplitudeAnalytics, SentryCrash]));
  });

  test(
    'purchases: Apphud with a key, store without, Noop off mobile',
    () async {
      final log = MockAppLogger();
      expect(
        (await buildAppContainer(
          _allKeys,
          isMobile: true,
          logger: log,
        )).purchases,
        isA<ApphudPurchases>(),
      );
      expect(
        (await buildAppContainer(
          const AppEnv(),
          isMobile: true,
          logger: log,
        )).purchases,
        isA<StorePurchases>(),
      );
      expect(
        (await buildAppContainer(
          _allKeys,
          isMobile: false,
          logger: log,
        )).purchases,
        isA<NoopPurchases>(),
      );
    },
  );

  test('push: HMS when HMS_PUSH is on (Android phones only)', () async {
    final log = MockAppLogger();
    final hms = await buildAppContainer(
      const AppEnv(hmsPush: true),
      isMobile: true,
      logger: log,
    );
    expect(hms.push, isA<HmsPush>()); // tests run as Android
    final desktop = await buildAppContainer(
      const AppEnv(hmsPush: true),
      isMobile: false,
      logger: log,
    );
    expect(desktop.push, isA<NoopPush>());
  });

  test('sign-in: Google with a server client id; nothing off mobile', () async {
    final log = MockAppLogger();
    final mobile = await buildAppContainer(
      _allKeys,
      isMobile: true,
      logger: log,
    );
    expect(mobile.signIn.map((p) => p.id), [
      'google',
    ]); // tests run as Android: no Apple
    final desktop = await buildAppContainer(
      _allKeys,
      isMobile: false,
      logger: log,
    );
    expect(desktop.signIn, isEmpty);
  });

  test(
    'llm: remote with a key, local with a model url, none with an empty env',
    () async {
      final log = MockAppLogger();
      final empty = await buildAppContainer(
        const AppEnv(),
        isMobile: true,
        logger: log,
      );
      expect(empty.llm, isNull);
      expect(empty.localLlm, isNull);
      final keyed = await buildAppContainer(
        _allKeys,
        isMobile: true,
        logger: log,
      );
      expect(keyed.llm, isA<RemoteLlm>());
      expect(keyed.localLlm, isA<LocalLlm>());
    },
  );
}
