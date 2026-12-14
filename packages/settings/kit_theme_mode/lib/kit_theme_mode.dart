import 'package:kit_storage/kit_storage.dart';
import 'package:material_ui/material_ui.dart';

/// Light / dark / system, persisted. Give [value] to `MaterialApp.themeMode`.
class ThemeModeController extends ValueNotifier<ThemeMode> {
  ThemeModeController(this._storage) : super(ThemeMode.system);

  final KeyValueStorage _storage;
  static const _key = 'kit_theme_mode.mode';

  /// Reads the saved mode; an unknown value stays [ThemeMode.system].
  Future<void> load() async {
    final saved = await _storage.getString(_key);
    value = ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  Future<void> set(ThemeMode mode) async {
    value = mode;
    await _storage.setString(_key, mode.name);
  }
}

/// A settings row with system / light / dark.
class ThemeModeTile extends StatelessWidget {
  const ThemeModeTile({
    super.key,
    required this.controller,
    this.title = 'Theme',
    this.labels = const {
      ThemeMode.system: 'System',
      ThemeMode.light: 'Light',
      ThemeMode.dark: 'Dark',
    },
  });

  final ThemeModeController controller;
  final String title;
  final Map<ThemeMode, String> labels;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: controller,
    builder: (context, mode, _) => ListTile(
      title: Text(title),
      trailing: SegmentedButton<ThemeMode>(
        showSelectedIcon: false,
        segments: [
          for (final m in ThemeMode.values)
            ButtonSegment(value: m, label: Text(labels[m] ?? m.name)),
        ],
        selected: {mode},
        onSelectionChanged: (s) => controller.set(s.single),
      ),
    ),
  );
}
