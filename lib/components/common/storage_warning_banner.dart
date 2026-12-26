import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/storage_status.dart';
import 'package:mml_admin/models/storage_usage.dart';
import 'package:mml_admin/services/storage.dart';
import 'package:mml_admin/theme/wkd_space.dart';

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
      default:
        return storage.name;
    }
  }

  /// Builds the banner.
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<StorageStatus?>(
      valueListenable: StorageService.getInstance().status,
      builder: (context, status, _) {
        var full = status?.full ?? [];
        if (full.isEmpty) {
          return const SizedBox.shrink();
        }

        var locales = AppLocalizations.of(context)!;
        var colors = Theme.of(context).colorScheme;
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(
            WkdSpace.s4 * 1.25,
            WkdSpace.s1,
            WkdSpace.s4 * 1.25,
            WkdSpace.s2,
          ),
          padding: const EdgeInsets.all(WkdSpace.s3),
          decoration: BoxDecoration(
            color: colors.errorContainer,
            borderRadius: BorderRadius.circular(WkdShape.medium),
          ),
          child: Row(
            children: [
              Icon(Symbols.warning, fill: 1, color: colors.onErrorContainer),
              const SizedBox(width: WkdSpace.s3),
              Expanded(
                child: Text(
                  full
                      .map(
                        (storage) => locales.storageFull(
                          label(locales, storage),
                          storage.usedPercent.round(),
                        ),
                      )
                      .join('\n'),
                  style: TextStyle(color: colors.onErrorContainer),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
