import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/settings/settings.dart';
import 'package:mml_admin/views/settings/categories/settings_entry.dart';
import 'package:mml_admin/views/settings/settings_share.dart';
import 'package:mml_admin/views/settings/share_links.dart';

/// Share options and links of the admin.
class SettingsShare extends StatelessWidget {
  /// View model of the settings.
  final SettingsViewModel vm;

  /// Initializes the settings.
  const SettingsShare({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsEntry(
          icon: Symbols.share,
          title: locales.shareSettings,
          info: locales.shareSettingsInfo,
          form: const SettingsShareScreen(),
        ),
        if (vm.canShare)
          SettingsEntry(
            icon: Symbols.link,
            title: locales.shareMyLinks,
            info: locales.shareMyLinksInfo,
            form: const ShareLinksScreen(),
          ),
      ],
    );
  }
}
