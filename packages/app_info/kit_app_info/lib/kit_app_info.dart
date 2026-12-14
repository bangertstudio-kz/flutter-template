import 'package:package_info_plus/package_info_plus.dart';

/// Which backend and settings a build targets: `--dart-define=FLAVOR=prod`.
enum AppFlavor {
  dev,
  prod;

  static AppFlavor get current =>
      values.asNameMap()[const String.fromEnvironment('FLAVOR')] ?? dev;
}

/// Version and build of the running app.
class AppInfo {
  const AppInfo({
    required this.appName,
    required this.packageName,
    required this.version,
    required this.buildNumber,
    required this.flavor,
  });

  static Future<AppInfo> load() async {
    final p = await PackageInfo.fromPlatform();
    return AppInfo(
      appName: p.appName,
      packageName: p.packageName,
      version: p.version,
      buildNumber: p.buildNumber,
      flavor: AppFlavor.current,
    );
  }

  final String appName;
  final String packageName;
  final String version;
  final String buildNumber;
  final AppFlavor flavor;

  /// e.g. "1.2.0 (42) dev".
  String get label =>
      '$version ($buildNumber)${flavor == AppFlavor.prod ? '' : ' ${flavor.name}'}';
}
