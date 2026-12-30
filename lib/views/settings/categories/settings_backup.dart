import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/inline_status.dart';
import 'package:mml_admin/components/common/usage_bar.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/extensions/backup/backup_display.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/backup/backup_status.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/backup/backup_target_state.dart';
import 'package:mml_admin/view_models/settings/settings_backup.dart';
import 'package:mml_admin/views/settings/categories/settings_entry.dart';
import 'package:mml_admin/views/settings/settings_backup_rule.dart';

/// Backup of the records to a folder of the server.
class SettingsBackup extends StatelessWidget {
  /// View model of the backup.
  final SettingsBackupViewModel vm;

  /// State of the backup.
  final BackupStatus status;

  /// Initializes the settings.
  const SettingsBackup({super.key, required this.vm, required this.status});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (status.state != BackupTargetState.notConfigured)
            WkdSwitchTile(
              secondary: const Icon(Symbols.backup),
              title: Text(locales.backupUse),
              subtitle: Text(
                status.isSetUp
                    ? locales.backupUseInfo
                    : locales.backupUseOffInfo,
              ),
              value: status.isSetUp,
              onChanged: vm.connecting ? null : vm.setEnabled,
            ),
          if (status.isSetUp ||
              status.state == BackupTargetState.notConfigured ||
              vm.problem != null)
            _folder(context, locales),
          if (status.isSetUp)
            SettingsEntry(
              icon: Symbols.folder_managed,
              title: locales.backupNames,
              info: locales.backupNamesInfo,
              form: const SettingsBackupRuleScreen(),
            ),
        ],
      ),
    );
  }

  /// Shows the state and the usage of the folder and, if it cannot be used,
  /// the button to check it again.
  Widget _folder(BuildContext context, AppLocalizations locales) {
    var state = vm.problem ?? status.state;
    var isConnected = state == BackupTargetState.connected;
    return ListTile(
      leading: const Icon(Symbols.hard_drive),
      title: Text(locales.backupFolder),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: WkdSpace.s1,
        children: [
          InlineStatus(text: state.message(locales), kind: state.kind),
          if (isConnected && status.totalBytes != null)
            UsageBar(
              used: status.totalBytes! - (status.freeBytes ?? 0),
              total: status.totalBytes!,
            ),
        ],
      ),
      trailing: isConnected || !status.isSetUp
          ? null
          : FilledButton.tonal(
              onPressed: vm.connecting ? null : () => vm.connect(context),
              child: Text(
                state == BackupTargetState.otherFolder
                    ? locales.backupConnect
                    : locales.backupCheck,
              ),
            ),
    );
  }
}
