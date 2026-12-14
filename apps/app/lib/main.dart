import 'dart:async';

import 'package:app/demo/demo_screen.dart';
import 'package:app/di/app_container.dart';
import 'package:app/di/app_container_factory.dart';
import 'package:app/di/uncaught_errors.dart';
import 'package:app/env/app_env.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:depend/depend.dart';
import 'package:kit_debug_tools/kit_debug_tools.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runZonedGuarded(() {
    WidgetsFlutterBinding.ensureInitialized();
    runApp(
      DependencyScope<AppContainer, AppContainerFactory>(
        factory: AppContainerFactory(const AppEnv.fromDefines()),
        // Nothing to report to yet: say so on screen rather than a blank app.
        errorBuilder: (error) => StartupErrorApp(error: error),
        builder: (_) => const App(),
      ),
    );
  }, reportZoneError);
}

/// The brand color: the whole Material 3 scheme is generated from it.
const _seed = Color(0xFF3B6EF5);
final _light = ThemeData(colorSchemeSeed: _seed);
final _dark = ThemeData(colorSchemeSeed: _seed, brightness: Brightness.dark);

/// The app: theme and language from the container, the demo screen as home.
class App extends StatelessWidget {
  /// Creates the app.
  const App({super.key});

  /// The debug button floats above the navigator and pushes onto it.
  static final navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    final c = context.services;
    return ListenableBuilder(
      listenable: Listenable.merge([c.themeMode, c.locale]),
      builder: (context, _) => MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        theme: _light,
        darkTheme: _dark,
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
  /// Shows [error] under a localized "failed to start" line.
  const StartupErrorApp({super.key, required this.error});

  /// What `buildAppContainer` threw.
  final Object? error;

  @override
  Widget build(BuildContext context) => MaterialApp(
    supportedLocales: supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              AppLocalizations.of(context).startupFailed('$error'),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    ),
  );
}
