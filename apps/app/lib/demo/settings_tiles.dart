import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The app's own row for kit_theme_mode: the package gives the controller,
/// the look is yours.
class ThemeTile extends StatelessWidget {
  /// Creates the tile.
  const ThemeTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final controller = context.services.themeMode;
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, mode, _) => ListTile(
        title: Text(l.settingsTheme),
        trailing: SegmentedButton<ThemeMode>(
          showSelectedIcon: false,
          segments: [
            for (final m in ThemeMode.values)
              ButtonSegment(
                value: m,
                label: Text(switch (m) {
                  ThemeMode.system => l.settingsSystem,
                  ThemeMode.light => l.themeLight,
                  ThemeMode.dark => l.themeDark,
                }),
              ),
          ],
          selected: {mode},
          onSelectionChanged: (s) => controller.set(s.single),
        ),
      ),
    );
  }
}

/// The app's own row for kit_locale.
class LanguageTile extends StatelessWidget {
  /// Creates the tile.
  const LanguageTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final controller = context.services.locale;
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, locale, _) => ListTile(
        title: Text(l.settingsLanguage),
        trailing: DropdownButton<Locale?>(
          value: locale,
          onChanged: controller.set,
          items: [
            DropdownMenuItem(value: null, child: Text(l.settingsSystem)),
            for (final locale in controller.supportedLocales)
              DropdownMenuItem(value: locale, child: _LanguageName(locale)),
          ],
        ),
      ),
    );
  }
}

/// A language's own name: a user looks for "English", not "Английский".
class _LanguageName extends StatelessWidget {
  const _LanguageName(this.locale);

  static const _names = {'ru': 'Русский', 'en': 'English'};

  final Locale locale;

  @override
  Widget build(BuildContext context) {
    final code = locale.languageCode;
    final name = _names[code] ?? code;
    return Text(name);
  }
}
