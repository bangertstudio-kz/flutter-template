import 'package:kit_storage/kit_storage.dart';
import 'package:material_ui/material_ui.dart';

/// The app language, persisted; null means "follow the system". Give
/// [value] to `MaterialApp.locale`.
class LocaleController extends ValueNotifier<Locale?> {
  LocaleController(this._storage, this.supported) : super(null);

  final KeyValueStorage _storage;
  final List<Locale> supported;
  static const _key = 'kit_locale.locale';

  /// Reads the saved language; one the app no longer supports is ignored.
  Future<void> load() async {
    final saved = await _storage.getString(_key);
    value = supported.where((l) => l.toLanguageTag() == saved).firstOrNull;
  }

  /// [locale] null returns to the system language.
  Future<void> set(Locale? locale) async {
    value = locale;
    if (locale == null) {
      await _storage.remove(_key);
    } else {
      await _storage.setString(_key, locale.toLanguageTag());
    }
  }
}
