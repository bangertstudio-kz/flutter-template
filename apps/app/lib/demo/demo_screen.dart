import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:depend/depend.dart';
import 'package:kit_debug_tools/kit_debug_tools.dart';
import 'package:material_ui/material_ui.dart';

import 'analytics_tile.dart';
import 'app_info_tile.dart';
import 'share_tile.dart';
import 'sign_in_tile.dart';
import 'review_tile.dart';
import 'biometrics_tile.dart';
import 'geo_tile.dart';
import 'media_tile.dart';
import 'notifications_tile.dart';
import 'purchases_tile.dart';
import 'crash_tile.dart';
import 'http_tile.dart';
import 'llm_tile.dart';
import 'logger_tile.dart';
import 'push_tile.dart';
import 'settings_tiles.dart';
import 'state_tile.dart';

/// One tile per kit_ package. Removing a package: delete its tile file and
/// its line here.
const demoTiles = <Widget>[
  ThemeTile(),
  LanguageTile(),
  AppInfoTile(),
  LoggerTile(),
  AnalyticsTile(),
  CrashTile(),
  StateTile(),
  PushTile(),
  HttpTile(),
  ShareTile(),
  ReviewTile(),
  BiometricsTile(),
  GeoTile(),
  MediaTile(),
  NotificationsTile(),
  PurchasesTile(),
  SignInTile(),
  LlmTile(),
];

class DemoScreen extends StatelessWidget {
  const DemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final talker = DependencyProvider.of<AppContainer>(
      context,
      listen: false,
    ).talker;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).appTitle),
        actions: [if (talker != null) DebugButton(talker: talker)],
      ),
      body: ListView(children: demoTiles),
    );
  }
}

/// A row with a title, a subtitle and one action button.
class DemoTile extends StatelessWidget {
  const DemoTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.action,
    required this.onPressed,
  });

  final String title;
  final String subtitle;
  final String action;
  final void Function(BuildContext context) onPressed;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    subtitle: Text(subtitle),
    trailing: FilledButton(
      onPressed: () => onPressed(context),
      child: Text(action),
    ),
  );
}
