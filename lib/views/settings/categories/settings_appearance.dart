import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/section_dropdown.dart';
import 'package:mml_admin/extensions/settings/app_language.dart';
import 'package:mml_admin/extensions/settings/color_palette.dart';
import 'package:mml_admin/extensions/settings/theme_mode.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_size.dart';
import 'package:mml_admin/types/settings/app_language.dart';
import 'package:mml_admin/types/settings/color_palette.dart';
import 'package:mml_admin/view_models/settings/settings_appearance.dart';

/// Theme mode, colors and language of the app.
class SettingsAppearance extends StatelessWidget {
  /// View model of the appearance.
  final SettingsAppearanceViewModel vm;

  /// Initializes the settings.
  const SettingsAppearance({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: vm.appearance,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: const Icon(Symbols.contrast),
            title: Text(locales.themeMode),
            subtitle: Text(locales.themeModeInfo),
            trailing: SizedBox(
              width: WkdSize.dropdown,
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: [
                  for (final mode in ThemeMode.values)
                    ButtonSegment(
                      value: mode,
                      icon: Icon(mode.icon),
                      tooltip: mode.label(locales),
                    ),
                ],
                selected: {vm.appearance.themeMode},
                onSelectionChanged: (modes) =>
                    vm.appearance.setThemeMode(modes.single),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Symbols.palette),
            title: Text(locales.colors),
            subtitle: Text(locales.colorsInfo),
            trailing: SectionDropdown<ColorPalette>(
              values: vm.palettes,
              selected: vm.palette,
              label: (palette) => palette.label(locales),
              icon: (palette) => palette.icon(Theme.of(context).brightness),
              onSelected: vm.appearance.setPalette,
            ),
          ),
          ListTile(
            leading: const Icon(Symbols.language),
            title: Text(locales.language),
            subtitle: Text(locales.languageInfo),
            trailing: SectionDropdown<AppLanguage>(
              values: AppLanguage.values,
              selected: vm.appearance.language,
              label: (language) => language.label(locales),
              onSelected: vm.appearance.setLanguage,
            ),
          ),
        ],
      ),
    );
  }
}
