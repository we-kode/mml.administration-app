import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/common/info_title.dart';
import 'package:mml_admin/components/forms/share_options_fields.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/share_settings.dart';
import 'package:mml_admin/view_models/settings/settings_share.dart';
import 'package:provider/provider.dart';

/// Form, shown in a side sheet, to edit the settings of share links.
class SettingsShareScreen extends StatelessWidget {
  /// Initializes the instance.
  const SettingsShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SettingsShareViewModel>(
      create: (context) => SettingsShareViewModel(),
      builder: (context, _) {
        var vm = Provider.of<SettingsShareViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;

        return FormPane(
          title: locales.shareSettings,
          onClose: () => Navigator.pop(context),
          onSave: () => vm.save(context),
          child: AsyncContent(
            load: () => vm.init(),
            builder: (context, result) {
              return Consumer<SettingsShareViewModel>(
                builder: (context, vm, _) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (vm.canSetDefaults) ...[
                      FormSectionTitle(locales.shareAdminLinks),
                      ShareOptionsFields(options: vm.options),
                      WkdSwitchTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(locales.shareUseAsDefault),
                        value: vm.useDefaults,
                        onChanged: vm.useDefaultsChanged,
                      ),
                      verticalSpacer,
                    ],
                    if (vm.canChangeServerSettings) ...[
                      FormSectionTitle(locales.shareClientLinks),
                      WkdSwitchTile(
                        contentPadding: EdgeInsets.zero,
                        title: InfoTitle(
                          title: locales.shareUserSettingsAllowed,
                          info: locales.shareUserSettingsInfo,
                        ),
                        value: vm.serverSettings.userSettingsAllowed,
                        onChanged: vm.userSettingsAllowedChanged,
                      ),
                      if (!vm.serverSettings.userSettingsAllowed)
                        ShareOptionsFields(
                          options: vm.serverSettings.userOptions,
                        ),
                      verticalSpacer,
                      FormSectionTitle(
                        locales.shareSearchLinks,
                        info: locales.shareSearchLinksInfo,
                      ),
                      DropdownButtonFormField<int>(
                        initialValue:
                            ShareSettings.searchLinkRetentionChoices.contains(
                              vm.serverSettings.searchLinkRetentionDays,
                            )
                            ? vm.serverSettings.searchLinkRetentionDays
                            : ShareSettings.defaultSearchLinkRetentionDays,
                        decoration: InputDecoration(
                          labelText: locales.shareSearchLinkRetention,
                        ),
                        items: [
                          for (var days
                              in ShareSettings.searchLinkRetentionChoices)
                            DropdownMenuItem(
                              value: days,
                              child: Text(locales.durationDays(days)),
                            ),
                        ],
                        onChanged: (days) =>
                            vm.serverSettings.searchLinkRetentionDays =
                                days ??
                                vm.serverSettings.searchLinkRetentionDays,
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
