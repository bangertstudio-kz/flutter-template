import 'package:app/demo/analytics_tile.dart';
import 'package:app/demo/app_info_tile.dart';
import 'package:app/demo/biometrics_tile.dart';
import 'package:app/demo/crash_tile.dart';
import 'package:app/demo/geo_tile.dart';
import 'package:app/demo/http_tile.dart';
import 'package:app/demo/llm_tile.dart';
import 'package:app/demo/logger_tile.dart';
import 'package:app/demo/media_tile.dart';
import 'package:app/demo/notifications_tile.dart';
import 'package:app/demo/purchases_tile.dart';
import 'package:app/demo/push_tile.dart';
import 'package:app/demo/review_tile.dart';
import 'package:app/demo/settings_tiles.dart';
import 'package:app/demo/share_tile.dart';
import 'package:app/demo/sign_in_tile.dart';
import 'package:app/demo/state_tile.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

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
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).appTitle)),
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
