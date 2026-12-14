import 'package:app/di/app_container.dart';
import 'package:app/env/app_env.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_analytics/kit_analytics.dart';
import 'package:kit_analytics_amplitude/kit_analytics_amplitude.dart';
import 'package:kit_analytics_appmetrica/kit_analytics_appmetrica.dart';
import 'package:kit_analytics_facebook/kit_analytics_facebook.dart';
import 'package:kit_auth_apple/kit_auth_apple.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_crash_appmetrica/kit_crash_appmetrica.dart';
import 'package:kit_crash_sentry/kit_crash_sentry.dart';
import 'package:kit_hms_push_notification/kit_hms_push_notification.dart';
import 'package:kit_http_dio/kit_http_dio.dart';
import 'package:kit_llm_local/kit_llm_local.dart';
import 'package:kit_llm_remote/kit_llm_remote.dart';
import 'package:kit_logger/kit_logger.dart';
import 'package:kit_purchases/kit_purchases.dart';
import 'package:kit_purchases_apphud/kit_purchases_apphud.dart';
import 'package:kit_purchases_store/kit_purchases_store.dart';
import 'package:kit_push_notification/kit_push_notification.dart';
import 'package:kit_share_plus/kit_share_plus.dart';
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

/// The container as it is on [platform], logging into [logger].
Future<AppContainer> _build(
  AppEnv env, {
  TargetPlatform platform = TargetPlatform.android,
  MockLogger? logger,
}) => buildAppContainer(
  env,
  platform: platform,
  web: false,
  logger: logger ?? MockLogger(),
);

List<Type> _types(AppContainer c) => [
  ...(c.analytics as MultiAnalytics).children.map((a) => a.runtimeType),
  ...(c.crash as MultiCrashReporter).children.map((a) => a.runtimeType),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('buildAppContainer', () {
    test(
      'with an empty env wires only log-backed providers and warns',
      () async {
        final logger = MockLogger();
        final c = await _build(const AppEnv(), logger: logger);
        expect(_types(c), [LoggerAnalytics, LoggerCrashReporter]);
        expect(
          logger.entries.where((e) => e.level == LogLevel.warning),
          isNotEmpty,
        );
        expect(logger.entries.where((e) => e.level == LogLevel.error), isEmpty);
        expect(c.push, isA<NoopPushService>());
        expect(c.http, isA<DioHttpClient>());
        expect(c.share, isA<SharePlusShareService>());
        expect(c.llm, isNull);
        expect(c.localLlm, isNull);
        expect(c.socketUrl, isNull);
      },
    );

    test('with every key on a phone wires every adapter', () async {
      final c = await _build(_allKeys);
      expect(
        _types(c),
        containsAll([
          AppMetricaAnalytics,
          AmplitudeAnalytics,
          FacebookAnalytics,
          AppMetricaCrashReporter,
          SentryCrashReporter,
        ]),
      );
      expect(c.purchases, isA<ApphudPurchasesService>());
      expect(c.llm, isA<RemoteLlmEngine>());
      expect(c.localLlm, isA<LocalLlmEngine>());
    });

    test('on desktop skips mobile-only SDKs', () async {
      final c = await _build(_allKeys, platform: TargetPlatform.macOS);
      expect(_types(c), isNot(contains(AppMetricaAnalytics)));
      expect(_types(c), isNot(contains(FacebookAnalytics)));
      expect(_types(c), isNot(contains(AppMetricaCrashReporter)));
      expect(_types(c), containsAll([AmplitudeAnalytics, SentryCrashReporter]));
      expect(c.purchases, isA<NoopPurchasesService>());
      expect(c.signIn, isEmpty);
    });

    test('without an Apphud key uses the store on a phone', () async {
      final c = await _build(const AppEnv());
      expect(c.purchases, isA<StorePurchasesService>());
    });

    test('uses Huawei push only on Android with HMS_PUSH', () async {
      const env = AppEnv(hmsPush: true);
      expect((await _build(env)).push, isA<HmsPushService>());
      expect(
        (await _build(env, platform: TargetPlatform.iOS)).push,
        isA<NoopPushService>(),
      );
    });

    test(
      'offers Apple sign-in on iOS and Google with a server client id',
      () async {
        final ios = await _build(_allKeys, platform: TargetPlatform.iOS);
        expect(ios.signIn.first, isA<AppleSignInProvider>());
        expect((await _build(_allKeys)).signIn.map((p) => p.id), ['google']);
      },
    );

    test('survives a malformed URL define', () async {
      final c = await _build(
        const AppEnv(
          llmApiKey: 'k',
          llmBaseUrl: 'http://[bad',
          llmLocalModelUrl: 'http://[bad',
        ),
      );
      expect(c.llm, isNull);
      expect(c.localLlm, isNull);
    });
  });
}
