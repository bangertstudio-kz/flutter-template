/// The running app's version, build number and build flavor.
library;

import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Which backend and settings a build targets: `--dart-define=FLAVOR=prod`.
enum AppFlavor {
  /// Development: debug tools on, test backend.
  dev,

  /// Production.
  prod;

  /// The flavor from `FLAVOR`. When it is missing or misspelled, a release
  /// build is [prod] (so no debug menu ships) and any other build is [dev].
  static AppFlavor get current =>
      values.asNameMap()[const String.fromEnvironment('FLAVOR')] ??
      (kReleaseMode ? prod : dev);
}

/// Version and build of the running app.
class AppInfo {
  /// Creates the info; use [load] in the app.
  const AppInfo({
    required this.appName,
    required this.packageName,
    required this.version,
    required this.buildNumber,
    required this.flavor,
  });

  /// Reads the info from the platform and the current [AppFlavor].
  static Future<AppInfo> load() async {
    final info = await PackageInfo.fromPlatform();
    return AppInfo(
      appName: info.appName,
      packageName: info.packageName,
      version: info.version,
      buildNumber: info.buildNumber,
      flavor: AppFlavor.current,
    );
  }

  /// The user-visible app name.
  final String appName;

  /// The bundle id / application id.
  final String packageName;

  /// The version, e.g. "1.2.0".
  final String version;

  /// The build number, e.g. "42".
  final String buildNumber;

  /// The flavor this build targets.
  final AppFlavor flavor;

  /// Version, build and flavor for an about row, e.g. "1.2.0 (42) dev"; the
  /// flavor is left out for [AppFlavor.prod].
  String get label {
    final versionAndBuild = '$version ($buildNumber)';
    return flavor == AppFlavor.prod
        ? versionAndBuild
        : '$versionAndBuild ${flavor.name}';
  }
}
