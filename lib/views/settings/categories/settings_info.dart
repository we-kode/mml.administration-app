import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/settings/settings.dart';
import 'package:mml_admin/views/settings/categories/settings_entry.dart';
import 'package:mml_admin/views/settings/licenses.dart';

/// Version and licenses of the app.
class SettingsInfo extends StatelessWidget {
  /// Initializes the settings.
  const SettingsInfo({super.key});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: const Icon(Symbols.new_releases),
          title: Text(SettingsViewModel.version),
          subtitle: Text(locales.versionInfo),
        ),
        SettingsEntry(
          icon: Symbols.license,
          title: locales.licenses,
          info: locales.licensesInfo,
          form: const LicensesScreen(),
        ),
      ],
    );
  }
}
