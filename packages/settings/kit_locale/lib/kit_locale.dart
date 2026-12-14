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

/// A settings row with a dropdown: system plus every supported language.
class LocaleTile extends StatelessWidget {
  const LocaleTile({
    super.key,
    required this.controller,
    this.title = 'Language',
    this.systemLabel = 'System',
    this.names = const {},
  });

  final LocaleController controller;
  final String title;
  final String systemLabel;

  /// Display names by language tag, e.g. `{'ru': 'Русский'}`; tags otherwise.
  final Map<String, String> names;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: controller,
    builder: (context, locale, _) => ListTile(
      title: Text(title),
      trailing: DropdownButton<Locale?>(
        value: locale,
        onChanged: controller.set,
        items: [
          DropdownMenuItem(value: null, child: Text(systemLabel)),
          for (final l in controller.supported)
            DropdownMenuItem(
              value: l,
              child: Text(names[l.toLanguageTag()] ?? l.toLanguageTag()),
            ),
        ],
      ),
    ),
  );
}
