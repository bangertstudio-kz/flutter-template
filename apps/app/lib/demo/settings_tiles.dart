import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:depend/depend.dart';
import 'package:material_ui/material_ui.dart';

/// The app's own row for kit_theme_mode: the package gives the controller,
/// the look is yours.
class ThemeTile extends StatelessWidget {
  const ThemeTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final controller = DependencyProvider.of<AppContainer>(
      context,
      listen: false,
    ).themeMode;
    final labels = {
      ThemeMode.system: l.settingsSystem,
      ThemeMode.light: l.themeLight,
      ThemeMode.dark: l.themeDark,
    };
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, mode, _) => ListTile(
        title: Text(l.settingsTheme),
        trailing: SegmentedButton<ThemeMode>(
          showSelectedIcon: false,
          segments: [
            for (final m in ThemeMode.values)
              ButtonSegment(value: m, label: Text(labels[m]!)),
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
  const LanguageTile({super.key});

  static const _names = {'ru': 'Русский', 'en': 'English'};

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final controller = DependencyProvider.of<AppContainer>(
      context,
      listen: false,
    ).locale;
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, locale, _) => ListTile(
        title: Text(l.settingsLanguage),
        trailing: DropdownButton<Locale?>(
          value: locale,
          onChanged: controller.set,
          items: [
            DropdownMenuItem(value: null, child: Text(l.settingsSystem)),
            for (final x in controller.supported)
              DropdownMenuItem(
                value: x,
                child: Text(_names[x.languageCode] ?? x.toLanguageTag()),
              ),
          ],
        ),
      ),
    );
  }
}
