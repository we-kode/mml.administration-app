import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/key_hint.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/shortcut_keys.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Overview of the shortcuts of the app.
class SettingsShortcuts extends StatelessWidget {
  /// Initializes the settings.
  const SettingsShortcuts({super.key});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var control = ShortcutKeys.primary(locales);
    var alt = ShortcutKeys.alt;
    Widget row(String label, List<String> keys) =>
        ListTile(title: Text(label), trailing: KeyHint(keys.join(' ')));
    Widget section(String title, List<Widget> rows) => Padding(
      padding: const EdgeInsets.fromLTRB(
        WkdSpace.s4,
        0,
        WkdSpace.s4,
        WkdSpace.s4,
      ),
      child: Card.outlined(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: WkdSpace.s2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s4),
                child: FormSectionTitle(title),
              ),
              ...rows,
            ],
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        section(locales.shortcutsGeneral, [
          row(locales.shortcutSearch, [control, 'F']),
          row(locales.shortcutSettings, [control, alt, 'S']),
          row(locales.shortcutArea, [alt, '1…4']),
          row(locales.registerClient, [control, alt, 'R']),
          row(locales.uploadFiles, [control, alt, 'U']),
          row(locales.uploadFolder, [control, alt, 'D']),
        ]),
        section(locales.shortcutsList, [
          row(locales.shortcutMove, ['↑', '↓']),
          row(locales.shortcutOpen, [ShortcutKeys.enter]),
          row(locales.shortcutNew, [control, 'N']),
          row(locales.shortcutDelete, [ShortcutKeys.delete(locales)]),
          row(locales.shortcutReload, ['F5']),
        ]),
        section(locales.shortcutsForm, [
          row(locales.shortcutSave, [control, 'S']),
          row(locales.shortcutClose, [ShortcutKeys.escape]),
        ]),
      ],
    );
  }
}
