import 'dart:async';

import 'package:depend/depend.dart';
import 'package:flutter/foundation.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:material_ui/material_ui.dart';

import 'bootstrap.dart';
import 'demo/demo_screen.dart';
import 'di/app_container.dart';
import 'env/app_env.dart';

/// Where uncaught errors go. Null until the container is built.
BaseCrash? _crash;

void main() {
  runZonedGuarded(_main, (error, stack) {
    final crash = _crash;
    if (crash == null) {
      debugPrint('Uncaught before startup finished: $error\n$stack');
    } else {
      crash.record(error, stack);
    }
  });
}

Future<void> _main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final isMobile =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);
  final container = await buildAppContainer(
    const AppEnv.fromDefines(),
    isMobile: isMobile,
  );
  _crash = container.crash;

  // Framework errors (build, layout, paint) never reach the zone.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    container.crash.record(details.exception, details.stack);
  };
  // Errors the engine catches outside any Dart zone, e.g. platform channels.
  PlatformDispatcher.instance.onError = (error, stack) {
    container.crash.record(error, stack);
    return true;
  };

  await optional(
    'analytics',
    container.analytics.initialize,
    logger: container.logger,
    crash: container.crash,
  );
  await optional('crash', container.crash.initialize, logger: container.logger);

  runApp(
    DependencyProvider<AppContainer>(dependency: container, child: const App()),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) =>
      const MaterialApp(title: 'Template', home: DemoScreen());
}
