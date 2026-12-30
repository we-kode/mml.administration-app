import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/profile_button.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/settings/settings.dart';
import 'package:mml_admin/view_models/settings/settings_forms.dart';
import 'package:mml_admin/views/settings/categories/settings_entry.dart';
import 'package:mml_admin/views/settings/sessions.dart';
import 'package:mml_admin/views/settings/settings_connection.dart';
import 'package:provider/provider.dart';

/// Settings of the signed in admin and the connection of devices.
class SettingsAccount extends StatelessWidget {
  /// View model of the settings.
  final SettingsViewModel vm;

  /// Initializes the settings.
  const SettingsAccount({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (vm.user?.name case final name?)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              WkdSpace.s4,
              0,
              WkdSpace.s4,
              WkdSpace.s2,
            ),
            child: _card(context, locales, name),
          ),
        if (vm.canShowConnection)
          SettingsEntry(
            icon: Symbols.qr_code_2,
            title: locales.actualConnectionSettings,
            info: locales.connectionSettingsInfo,
            form: const SettingsConnectionScreen(),
          ),
        SettingsEntry(
          icon: Symbols.devices,
          title: locales.sessions,
          info: locales.sessionsInfo,
          form: const SessionsScreen(),
        ),
      ],
    );
  }

  /// Creates the card of the signed in admin with the instance and the action
  /// to change the password.
  Widget _card(BuildContext context, AppLocalizations locales, String name) {
    var theme = Theme.of(context);
    var initials = ProfileButton.initials(name);
    var muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(WkdSpace.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: WkdSpace.s4,
          children: [
            Row(
              spacing: WkdSpace.s4,
              children: [
                CircleAvatar(
                  radius: WkdSpace.s6,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.onPrimaryContainer,
                  child: initials == null
                      ? const Icon(Symbols.person)
                      : Text(initials, style: theme.textTheme.titleMedium),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: theme.textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        locales.actualUser,
                        style: muted,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (vm.instance != null)
                        Row(
                          spacing: WkdSpace.s1,
                          children: [
                            Icon(
                              Symbols.computer,
                              size: WkdSpace.s4,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            Flexible(
                              child: Tooltip(
                                message: locales.instance,
                                child: Text(
                                  vm.instance!,
                                  style: muted,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
            FilledButton.tonalIcon(
              onPressed: () async {
                if (await Provider.of<SettingsForms>(
                  context,
                  listen: false,
                ).leave(context)) {
                  await vm.changePassword();
                }
              },
              icon: const Icon(Symbols.lock),
              label: Text(locales.changePassword),
            ),
          ],
        ),
      ),
    );
  }
}
