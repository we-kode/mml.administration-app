import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/warning_banner.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/settings/storage_usage.dart';
import 'package:mml_admin/view_models/common/warnings.dart';

/// Banner that asks to extend the server storages whose usage reached the
/// warning threshold. Shows nothing while no storage reached it.
class StorageWarningBanner extends StatelessWidget {
  /// Initializes the instance.
  const StorageWarningBanner({super.key});

  /// Returns the translated name of the [storage].
  static String label(AppLocalizations locales, StorageUsage storage) {
    switch (storage.name) {
      case StorageUsage.records:
        return locales.storageRecords;
      case StorageUsage.data:
        return locales.storageData;
      case StorageUsage.backup:
        return locales.backup;
      default:
        return storage.name;
    }
  }

  /// Builds the banner.
  @override
  Widget build(BuildContext context) {
    var vm = WarningsViewModel();
    return ListenableBuilder(
      listenable: vm.storageChanges,
      builder: (context, _) {
        var full = vm.fullStorages;
        if (full.isEmpty) {
          return const SizedBox.shrink();
        }

        var locales = AppLocalizations.of(context)!;
        return WarningBanner(
          text: full
              .map(
                (storage) => locales.storageFull(
                  label(locales, storage),
                  storage.usedPercent.round(),
                ),
              )
              .join('\n'),
        );
      },
    );
  }
}
