import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:depend/depend.dart';
import 'package:kit_locale/kit_locale.dart';
import 'package:kit_theme_mode/kit_theme_mode.dart';
import 'package:material_ui/material_ui.dart';

class ThemeTile extends StatelessWidget {
  const ThemeTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ThemeModeTile(
      controller: DependencyProvider.of<AppContainer>(
        context,
        listen: false,
      ).themeMode,
      title: l.settingsTheme,
      labels: {
        ThemeMode.system: l.settingsSystem,
        ThemeMode.light: l.themeLight,
        ThemeMode.dark: l.themeDark,
      },
    );
  }
}

class LanguageTile extends StatelessWidget {
  const LanguageTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return LocaleTile(
      controller: DependencyProvider.of<AppContainer>(
        context,
        listen: false,
      ).locale,
      title: l.settingsLanguage,
      systemLabel: l.settingsSystem,
      names: const {'ru': 'Русский', 'en': 'English'},
    );
  }
}
