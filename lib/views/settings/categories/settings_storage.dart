import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/storage_warning_banner.dart';
import 'package:mml_admin/components/common/usage_bar.dart';
import 'package:mml_admin/components/forms/section_dropdown.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/settings/storage_status.dart';
import 'package:mml_admin/models/settings/storage_usage.dart';
import 'package:mml_admin/view_models/settings/settings.dart';

/// Usage of the storages of the server and the threshold of the warning.
class SettingsStorage extends StatelessWidget {
  /// View model of the settings.
  final SettingsViewModel vm;

  /// Usage of the storages.
  final StorageStatus status;

  /// Initializes the settings.
  const SettingsStorage({super.key, required this.vm, required this.status});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var storage in status.storages) _tile(context, locales, storage),
        ListTile(
          leading: const Icon(Symbols.notification_important),
          title: Text(locales.storageWarningThreshold),
          subtitle: Text(locales.storageWarningThresholdInfo),
          trailing: SectionDropdown<int>(
            values: {
              ...StorageStatus.thresholdChoices,
              status.warningThresholdPercent,
            }.toList()..sort(),
            selected: status.warningThresholdPercent,
            label: (percent) => '$percent %',
            onSelected: vm.updateStorageThreshold,
          ),
        ),
      ],
    );
  }

  Widget _tile(
    BuildContext context,
    AppLocalizations locales,
    StorageUsage storage,
  ) {
    var colors = Theme.of(context).colorScheme;
    var isFull = storage.usedPercent >= status.warningThresholdPercent;
    return ListTile(
      leading: Icon(
        isFull
            ? Symbols.warning
            : storage.name == StorageUsage.records
            ? Symbols.library_music
            : Symbols.hard_drive,
        color: isFull ? colors.error : null,
      ),
      title: Text(StorageWarningBanner.label(locales, storage)),
      subtitle: UsageBar(
        used: storage.usedBytes,
        total: storage.totalBytes,
        color: isFull ? colors.error : null,
      ),
    );
  }
}
