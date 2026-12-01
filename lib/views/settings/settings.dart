import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/components/storage_warning_banner.dart';
import 'package:mml_admin/components/vertical_spacer.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/storage_status.dart';
import 'package:mml_admin/models/storage_usage.dart';
import 'package:mml_admin/services/storage.dart';
import 'package:mml_admin/view_models/settings/settings.dart';
import 'package:mml_admin/views/settings/licenses.dart';
import 'package:mml_admin/views/settings/sessions.dart';
import 'package:mml_admin/views/settings/settings_compression.dart';
import 'package:mml_admin/views/settings/share_links.dart';
import 'package:mml_admin/views/settings/settings_share.dart';
import 'package:mml_admin/views/settings/settings_connection.dart';
import 'package:mml_admin/views/settings/settings_genre_bitrate.dart';
import 'package:mml_admin/views/settings/settings_upload_validation.dart';
import 'package:mml_admin/services/federation.dart';
import 'package:provider/provider.dart';

/// Screen to modify own app settings.
class SettingsScreen extends StatelessWidget {
  /// Initializes the instance.
  const SettingsScreen({super.key});

  /// Builds the settings screen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ChangeNotifierProvider<SettingsViewModel>(
        create: (context) => SettingsViewModel(),
        builder: (context, _) {
          var vm = Provider.of<SettingsViewModel>(context, listen: false);
          return FutureBuilder(
            future: vm.init(context),
            builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              return ListView(
                children: [
                  ListTile(
                    dense: true,
                    visualDensity: const VisualDensity(vertical: -4),
                    title: Text(
                      vm.locales.settings,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  if (vm.instance != null)
                    ListTile(
                      leading: const Icon(Symbols.computer),
                      title: Text('${vm.locales.instance}: ${vm.instance}'),
                    ),
                  ListTile(
                    leading: const Icon(Symbols.person),
                    trailing: ElevatedButton.icon(
                      onPressed: () {
                        vm.changePassword();
                      },
                      icon: const Icon(Symbols.lock),
                      label: Text(vm.locales.changePassword),
                    ),
                    title: Text('${vm.locales.actualUser}: ${vm.user!.name!}'),
                  ),
                  ListTile(
                    leading: const Icon(Symbols.qr_code_2),
                    title: Text(vm.locales.actualConnectionSettings),
                    onTap: () => showDialog(
                      barrierDismissible: false,
                      context: context,
                      builder: (BuildContext context) {
                        return const SettingsConnectionScreen();
                      },
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Symbols.devices),
                    title: Text(vm.locales.sessions),
                    onTap: () => showDialog(
                      barrierDismissible: false,
                      context: context,
                      builder: (BuildContext context) {
                        return const SessionsScreen();
                      },
                    ),
                  ),
                  const Divider(),
                  verticalSpacer,
                  ListTile(
                    dense: true,
                    visualDensity: const VisualDensity(vertical: -4),
                    title: Text(
                      vm.locales.uploadSettings,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Symbols.data_thresholding, fill: 1),
                    title: Text('${vm.locales.defaults} ${vm.locales.bitrate}'),
                    onTap: () => showDialog(
                      barrierDismissible: false,
                      context: context,
                      builder: (BuildContext context) {
                        return const SettingsCompressionScreen();
                      },
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Symbols.data_thresholding),
                    title: Text('${vm.locales.genre} ${vm.locales.bitrates}'),
                    onTap: () => showDialog(
                      barrierDismissible: false,
                      context: context,
                      builder: (BuildContext context) {
                        return const SettingsGenreBitrate();
                      },
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Symbols.rule),
                    title: Text(vm.locales.uploadValidation),
                    onTap: () => showDialog(
                      barrierDismissible: false,
                      context: context,
                      builder: (BuildContext context) {
                        return const SettingsUploadValidationScreen();
                      },
                    ),
                  ),
                  const Divider(),
                  if (vm.isShareSupported) ...[
                    verticalSpacer,
                    ListTile(
                      dense: true,
                      visualDensity: const VisualDensity(vertical: -4),
                      title: Text(
                        vm.locales.share,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Symbols.share),
                      title: Text(vm.locales.shareSettings),
                      onTap: () => showDialog(
                        barrierDismissible: false,
                        context: context,
                        builder: (BuildContext context) {
                          return const SettingsShareScreen();
                        },
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Symbols.link),
                      title: Text(vm.locales.shareMyLinks),
                      onTap: () => showDialog(
                        barrierDismissible: false,
                        context: context,
                        builder: (BuildContext context) {
                          return const ShareLinksScreen();
                        },
                      ),
                    ),
                    const Divider(),
                  ],
                  if (vm.instance != null) ...[
                    verticalSpacer,
                    ListTile(
                      dense: true,
                      visualDensity: const VisualDensity(vertical: -4),
                      title: Text(
                        vm.locales.sync,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Symbols.history),
                      trailing: DropdownMenu(
                        inputDecorationTheme: InputDecorationTheme(
                          isDense: true,
                        ),
                        selectOnly: true,
                        dropdownMenuEntries: [
                          for (var days in AuditRetention.allowedDays)
                            DropdownMenuEntry(
                              value: days,
                              label: _retentionLabel(vm.locales, days),
                            ),
                        ],
                        initialSelection: vm.auditRetentionDays,
                        onSelected: (value) {
                          if (value != null) {
                            vm.updateAuditRetention(value);
                          }
                        },
                      ),
                      title: Text(vm.locales.auditRetention),
                      subtitle: Text(vm.locales.auditRetentionInfo),
                    ),
                    const Divider(),
                  ],
                  ValueListenableBuilder<StorageStatus?>(
                    valueListenable: StorageService.getInstance().status,
                    builder: (context, status, _) => status == null
                        ? const SizedBox.shrink()
                        : _storageSection(context, vm, status),
                  ),
                  verticalSpacer,
                  ListTile(
                    dense: true,
                    visualDensity: const VisualDensity(vertical: -4),
                    title: Text(
                      vm.locales.cacheSettings,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Symbols.avg_pace),
                    trailing: DropdownMenu(
                      inputDecorationTheme: InputDecorationTheme(isDense: true),
                      selectOnly: true,
                      dropdownMenuEntries: [
                        DropdownMenuEntry(
                          value: 7,
                          label: vm.locales.cacheRangeWeek,
                        ),
                        DropdownMenuEntry(
                          value: 30,
                          label: vm.locales.cacheRangeMonth,
                        ),
                        DropdownMenuEntry(
                          value: 365,
                          label: vm.locales.cacheRangeYear,
                        ),
                        DropdownMenuEntry(
                          value: 3650,
                          label: vm.locales.cacheRangeNever,
                        ),
                      ],
                      initialSelection: vm.cacheManager.durationLimit,
                      onSelected: (value) {
                        vm.updateCacheLimits(duration: value);
                      },
                    ),
                    title: Text(vm.locales.cacheRemoveTime),
                  ),
                  verticalSpacer,
                  TextButton(
                    onPressed: () {
                      vm.clearCache();
                    },
                    child: ValueListenableBuilder<double>(
                      valueListenable: vm.cacheManager.cacheSizeMB,
                      builder: (context, size, _) {
                        return Text(
                          '${vm.locales.cacheRemove} (${size.toStringAsFixed(2)} MB)',
                        );
                      },
                    ),
                  ),
                  const Divider(),
                  verticalSpacer,
                  ListTile(
                    dense: true,
                    visualDensity: const VisualDensity(vertical: -4),
                    title: Text(
                      vm.locales.info,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Symbols.new_releases),
                    title: Text(SettingsViewModel.version),
                  ),
                  ListTile(
                    leading: const Icon(Symbols.license),
                    title: Text(vm.locales.licenses),
                    onTap: () => showDialog(
                      context: context,
                      builder: (context) => const LicensesDialog(),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _storageSection(
    BuildContext context,
    SettingsViewModel vm,
    StorageStatus status,
  ) {
    var colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        verticalSpacer,
        ListTile(
          dense: true,
          visualDensity: const VisualDensity(vertical: -4),
          title: Text(
            vm.locales.storage,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        for (var storage in status.storages)
          _storageTile(vm.locales, colors, storage, status),
        ListTile(
          leading: const Icon(Symbols.notification_important),
          trailing: DropdownMenu(
            inputDecorationTheme: InputDecorationTheme(isDense: true),
            selectOnly: true,
            dropdownMenuEntries: [
              for (var percent in {
                ...StorageStatus.thresholdChoices,
                status.warningThresholdPercent,
              }.toList()..sort())
                DropdownMenuEntry(value: percent, label: '$percent %'),
            ],
            initialSelection: status.warningThresholdPercent,
            onSelected: (value) {
              if (value != null) {
                vm.updateStorageThreshold(value);
              }
            },
          ),
          title: Text(vm.locales.storageWarningThreshold),
          subtitle: Text(vm.locales.storageWarningThresholdInfo),
        ),
        const Divider(),
      ],
    );
  }

  Widget _storageTile(
    AppLocalizations locales,
    ColorScheme colors,
    StorageUsage storage,
    StorageStatus status,
  ) {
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
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: storage.usedPercent / 100,
            color: isFull ? colors.error : null,
          ),
          const SizedBox(height: 4),
          Text(
            locales.storageUsage(
              _formatBytes(storage.usedBytes),
              _formatBytes(storage.totalBytes),
              storage.usedPercent.toStringAsFixed(1),
            ),
          ),
        ],
      ),
    );
  }

  String _formatBytes(int bytes) {
    var gb = bytes / (1024 * 1024 * 1024);
    return gb >= 1024
        ? '${(gb / 1024).toStringAsFixed(2)} TB'
        : '${gb.toStringAsFixed(1)} GB';
  }

  /// Returns the label of the audit log retention of [days].
  String _retentionLabel(AppLocalizations locales, int days) {
    switch (days) {
      case 7:
        return locales.cacheRangeWeek;
      case 30:
        return locales.cacheRangeMonth;
      case 90:
        return locales.retentionThreeMonths;
      case 180:
        return locales.retentionSixMonths;
      case 365:
        return locales.cacheRangeYear;
      default:
        return locales.cacheRangeNever;
    }
  }
}
