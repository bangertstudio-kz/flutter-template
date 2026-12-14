import 'package:flutter_localizations/flutter_localizations.dart' as legacy;
import 'package:material_ui/material_ui.dart';

/// Add to `MaterialApp.localizationsDelegates` next to the app's own.
///
/// material_ui is a fork of Material with its own classes; screens built on
/// `package:flutter/material` (Talker, Peek, map_route and most of pub.dev)
/// look up Flutter's `MaterialLocalizations` and fail with "No
/// MaterialLocalizations found" without these.
const flutterMaterialLocalizations = <LocalizationsDelegate<Object>>[
  // ignore: deprecated_member_use, needed until those packages move to material_ui
  legacy.GlobalMaterialLocalizations.delegate,
];
