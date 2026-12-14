import 'dart:async';

import 'package:app/bootstrap.dart';
import 'package:app/demo/demo_screen.dart';
import 'package:app/di/app_container.dart';
import 'package:app/env/app_env.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:depend/depend.dart';
import 'package:flutter/foundation.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_debug_tools/kit_debug_tools.dart';
import 'package:material_ui/material_ui.dart';

/// Where uncaught errors go. Null until the container is built.
CrashReporter? _crash;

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
  final AppContainer container;
  try {
    container = await buildAppContainer(
      const AppEnv.fromDefines(),
      isMobile: isMobile,
    );
  } on Object catch (e, s) {
    // Nothing to report to yet: say so on screen rather than a blank app.
    debugPrint('App container failed: $e\n$s');
    runApp(StartupErrorApp(error: e));
    return;
  }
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

  await initServices(container);

  runApp(
    DependencyProvider<AppContainer>(dependency: container, child: const App()),
  );
}

/// The brand color: the whole Material 3 scheme is generated from it.
const _seed = Color(0xFF3B6EF5);

class App extends StatelessWidget {
  const App({super.key});

  /// The debug button floats above the navigator and pushes onto it.
  static final navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    final c = DependencyProvider.of<AppContainer>(context, listen: false);
    return ListenableBuilder(
      listenable: Listenable.merge([c.themeMode, c.locale]),
      builder: (context, _) => MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        theme: ThemeData(colorSchemeSeed: _seed),
        darkTheme: ThemeData(
          colorSchemeSeed: _seed,
          brightness: Brightness.dark,
        ),
        themeMode: c.themeMode.value,
        locale: c.locale.value,
        supportedLocales: supportedLocales,
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          // Screens built on package:flutter/material (Talker, Peek,
          // map_route, most of pub.dev) need Flutter's own localizations.
          ...flutterMaterialLocalizations,
        ],
        navigatorKey: navigatorKey,
        // Over every screen: the log is worth reaching from wherever the
        // thing being diagnosed went wrong.
        builder: (context, child) => DebugOverlay(
          tools: c.debugTools,
          navigatorKey: navigatorKey,
          child: child!,
        ),
        home: const DemoScreen(),
      ),
    );
  }
}

/// Shown when the app could not even build its services.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'The app failed to start.\n\n$error',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
}
