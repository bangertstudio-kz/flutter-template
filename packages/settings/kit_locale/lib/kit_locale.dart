import 'package:kit_storage/kit_storage.dart';
import 'package:material_ui/material_ui.dart';

/// The app language, persisted; null means "follow the system". Give
/// [value] to `MaterialApp.locale`.
class LocaleController extends ValueNotifier<Locale?> {
  /// Creates the controller; [supportedLocales] are the languages the app
  /// ships.
  LocaleController(this._storage, this.supportedLocales) : super(null);

  static const _key = 'kit_locale.locale';

  /// The languages the app ships, as given to `MaterialApp`.
  final List<Locale> supportedLocales;

  final KeyValueStorage _storage;

  /// Reads the saved language; one the app no longer supports is ignored.
  Future<void> load() async {
    final saved = await _storage.getString(_key);
    value = supportedLocales
        .where((l) => l.toLanguageTag() == saved)
        .firstOrNull;
  }

  /// Switches to [locale] and saves it; null returns to the system language.
  Future<void> set(Locale? locale) async {
    value = locale;
    if (locale == null) {
      await _storage.remove(_key);
    } else {
      await _storage.setString(_key, locale.toLanguageTag());
    }
  }
}
