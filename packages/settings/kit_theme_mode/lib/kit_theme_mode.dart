import 'package:kit_storage/kit_storage.dart';
import 'package:material_ui/material_ui.dart';

/// Light / dark / system, persisted. Give [value] to `MaterialApp.themeMode`.
class ThemeModeController extends ValueNotifier<ThemeMode> {
  /// Creates the controller, starting at [ThemeMode.system].
  ThemeModeController(this._storage) : super(ThemeMode.system);

  static const _key = 'kit_theme_mode.mode';

  final KeyValueStorage _storage;

  /// Reads the saved mode; an unknown value stays [ThemeMode.system].
  Future<void> load() async {
    final saved = await _storage.getString(_key);
    value = ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  /// Switches to [mode] and saves it.
  Future<void> set(ThemeMode mode) async {
    value = mode;
    await _storage.setString(_key, mode.name);
  }
}
