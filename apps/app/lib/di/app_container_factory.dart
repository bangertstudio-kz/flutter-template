import 'dart:async';

import 'package:app/di/app_container.dart';
import 'package:app/di/optional.dart';
import 'package:app/di/uncaught_errors.dart';
import 'package:app/env/app_env.dart';
import 'package:depend/depend.dart';
import 'package:flutter/foundation.dart';
import 'package:kit_logger/kit_logger.dart';

/// Builds the [AppContainer] for `DependencyScope` and starts its services.
final class AppContainerFactory extends DependencyFactory<AppContainer> {
  /// [platform] defaults to the running one; tests pass their own, plus a
  /// [logger] and `catchUncaught: false` (the test binding owns those hooks).
  AppContainerFactory(
    this.env, {
    TargetPlatform? platform,
    this.logger,
    this.debugMenu,
    this.catchUncaught = true,
  }) : platform = platform ?? defaultTargetPlatform;

  /// Keys and settings for [buildAppContainer].
  final AppEnv env;

  /// The platform providers are chosen for.
  final TargetPlatform platform;

  /// Replaces the Talker logger (tests).
  final Logger? logger;

  /// Forces the debug menu on or off.
  final bool? debugMenu;

  /// Whether uncaught errors go to the container's crash reporter.
  final bool catchUncaught;

  @override
  Future<AppContainer> create() async {
    final AppContainer c;
    try {
      c = await buildAppContainer(
        env,
        platform: platform,
        logger: logger,
        debugMenu: debugMenu,
      );
    } on Object catch (error, stackTrace) {
      // No logger yet and errorBuilder gets no stack: print it for the dev.
      debugPrint('App container failed: $error\n$stackTrace');
      rethrow;
    }
    if (catchUncaught) reportUncaughtErrors(c.crash);
    await _start(c);
    return c;
  }

  /// Starts every service that needs it, in order. Each step is [optional]:
  /// one failing SDK never keeps the app from starting.
  Future<void> _start(AppContainer c) async {
    Future<void> step(String name, FutureOr<void> Function() run) =>
        optional(name, run, logger: c.logger, crash: c.crash);

    // Crash first, so the steps after it are reported.
    await step('crash', c.crash.initialize);
    await step('analytics', c.analytics.initialize);
    await step('theme', c.themeMode.load);
    await step('locale', c.locale.load);
    await step('notifications', c.notifications.initialize);
    // in_app_purchase must listen from startup, or purchases never complete.
    await step('purchases', c.purchases.initialize);
  }
}
