import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/storage_warning_banner.dart';
import 'package:mml_admin/components/vertical_spacer.dart';
import 'package:mml_admin/extensions/app_language.dart';
import 'package:mml_admin/extensions/color_palette.dart';
import 'package:mml_admin/extensions/theme_mode.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_status.dart';
import 'package:mml_admin/models/statistics/statistics_status.dart';
import 'package:mml_admin/models/storage_status.dart';
import 'package:mml_admin/models/storage_usage.dart';
import 'package:mml_admin/services/ai.dart';
import 'package:mml_admin/services/federation.dart';
import 'package:mml_admin/services/statistics.dart';
import 'package:mml_admin/services/storage.dart';
import 'package:mml_admin/types/app_language.dart';
import 'package:mml_admin/types/color_palette.dart';
import 'package:mml_admin/view_models/settings/settings.dart';
import 'package:mml_admin/views/settings/licenses.dart';
import 'package:mml_admin/views/settings/sessions.dart';
import 'package:mml_admin/views/settings/settings_ai.dart';
import 'package:mml_admin/views/settings/settings_compression.dart';
import 'package:mml_admin/views/settings/settings_connection.dart';
import 'package:mml_admin/views/settings/settings_genre_bitrate.dart';
import 'package:mml_admin/views/settings/settings_share.dart';
import 'package:mml_admin/views/settings/settings_upload_validation.dart';
import 'package:mml_admin/views/settings/share_links.dart';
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
                  if (vm.canShowConnection)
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
                      vm.locales.display,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Symbols.contrast),
                    title: Text(vm.locales.themeMode),
                    trailing: SizedBox(
                      width: SettingsViewModel.dropdownWidth,
                      child: ListenableBuilder(
                        listenable: vm.appearance,
                        builder: (context, _) => SegmentedButton<ThemeMode>(
                          style: SettingsViewModel.modeButtonStyle,
                          showSelectedIcon: false,
                          segments: [
                            for (final mode in ThemeMode.values)
                              ButtonSegment(
                                value: mode,
                                icon: Icon(mode.icon),
                                tooltip: mode.label(vm.locales),
                              ),
                          ],
                          selected: {vm.appearance.themeMode},
                          onSelectionChanged: (modes) =>
                              vm.appearance.setThemeMode(modes.single),
                        ),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Symbols.palette),
                    title: Text(vm.locales.colors),
                    trailing: DropdownMenu<ColorPalette>(
                      width: SettingsViewModel.dropdownWidth,
                      inputDecorationTheme:
                          SettingsViewModel.dropdownDecoration,
                      selectOnly: true,
                      leadingIcon: vm.palette.icon(
                        Theme.of(context).brightness,
                      ),
                      dropdownMenuEntries: [
                        for (final palette in vm.palettes)
                          DropdownMenuEntry(
                            value: palette,
                            label: palette.label(vm.locales),
                            leadingIcon: palette.icon(
                              Theme.of(context).brightness,
                            ),
                          ),
                      ],
                      initialSelection: vm.palette,
                      onSelected: (palette) =>
                          vm.appearance.setPalette(palette!),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Symbols.language),
                    title: Text(vm.locales.language),
                    trailing: DropdownMenu<AppLanguage>(
                      width: SettingsViewModel.dropdownWidth,
                      inputDecorationTheme:
                          SettingsViewModel.dropdownDecoration,
                      selectOnly: true,
                      dropdownMenuEntries: [
                        for (final language in AppLanguage.values)
                          DropdownMenuEntry(
                            value: language,
                            label: language.label(vm.locales),
                          ),
                      ],
                      initialSelection: vm.appearance.language,
                      onSelected: (language) =>
                          vm.appearance.setLanguage(language!),
                    ),
                  ),
                  const Divider(),
                  if (vm.canChangeCompression ||
                      vm.canChangeUploadValidation) ...[
                    verticalSpacer,
                    ListTile(
                      dense: true,
                      visualDensity: const VisualDensity(vertical: -4),
                      title: Text(
                        vm.locales.uploadSettings,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    if (vm.canChangeCompression)
                      ListTile(
                        leading: const Icon(Symbols.data_thresholding, fill: 1),
                        title: Text(
                          '${vm.locales.defaults} ${vm.locales.bitrate}',
                        ),
                        onTap: () => showDialog(
                          barrierDismissible: false,
                          context: context,
                          builder: (BuildContext context) {
                            return const SettingsCompressionScreen();
                          },
                        ),
                      ),
                    if (vm.canChangeCompression)
                      ListTile(
                        leading: const Icon(Symbols.data_thresholding),
                        title: Text(
                          '${vm.locales.genre} ${vm.locales.bitrates}',
                        ),
                        onTap: () => showDialog(
                          barrierDismissible: false,
                          context: context,
                          builder: (BuildContext context) {
                            return const SettingsGenreBitrate();
                          },
                        ),
                      ),
                    if (vm.canChangeUploadValidation)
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
                  ],
                  if (vm.isShareSupported &&
                      (vm.canShare || vm.canChangeShareSettings)) ...[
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
                    if (vm.canShare)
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
                        width: SettingsViewModel.dropdownWidth,
                        inputDecorationTheme:
                            SettingsViewModel.dropdownDecoration,
                        selectOnly: true,
                        dropdownMenuEntries: [
                          for (var days in AuditRetention.allowedDays)
                            DropdownMenuEntry(
                              value: days,
                              label: _retentionLabel(vm.locales, days),
                            ),
                        ],
                        enabled: vm.canChangeFederation,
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
                  ValueListenableBuilder<AiStatus?>(
                    valueListenable: AiService.getInstance().status,
                    builder: (context, status, _) =>
                        status == null || !vm.canChangeAi
                        ? const SizedBox.shrink()
                        : _aiSection(context, vm),
                  ),
                  ValueListenableBuilder<StatisticsStatus?>(
                    valueListenable: StatisticsService.getInstance().status,
                    builder: (context, status, _) =>
                        status == null || !vm.canChangeStatistics
                        ? const SizedBox.shrink()
                        : _statisticsSection(context, vm, status),
                  ),
                  ValueListenableBuilder<StorageStatus?>(
                    valueListenable: StorageService.getInstance().status,
                    builder: (context, status, _) =>
                        status == null || !vm.canChangeStorage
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
                      width: SettingsViewModel.dropdownWidth,
                      inputDecorationTheme:
                          SettingsViewModel.dropdownDecoration,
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

  Widget _aiSection(BuildContext context, SettingsViewModel vm) {
    return Column(
      children: [
        verticalSpacer,
        ListTile(
          dense: true,
          visualDensity: const VisualDensity(vertical: -4),
          title: Text(
            vm.locales.aiNavigation,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        ListTile(
          leading: const Icon(Symbols.auto_awesome),
          title: Text(vm.locales.aiProcessing),
          subtitle: Text(vm.locales.aiEnabledInfo),
          onTap: () => showDialog(
            barrierDismissible: false,
            context: context,
            builder: (BuildContext context) => const SettingsAiScreen(),
          ),
        ),
        const Divider(),
      ],
    );
  }

  Widget _statisticsSection(
    BuildContext context,
    SettingsViewModel vm,
    StatisticsStatus status,
  ) {
    var locales = vm.locales;
    return Column(
      children: [
        verticalSpacer,
        ListTile(
          dense: true,
          visualDensity: const VisualDensity(vertical: -4),
          title: Text(
            locales.statistics,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        ListTile(
          leading: const Icon(Symbols.monitoring),
          title: Text(locales.statisticsEnabled),
          subtitle: Text(locales.statisticsEnabledInfo),
          trailing: Switch(
            value: status.enabled,
            onChanged: (value) => vm.updateStatisticsSetting(
              StatisticsService.enabledSettingKey,
              value,
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Symbols.calendar_month),
          title: Text(locales.statisticsRetentionDays),
          subtitle: Text(locales.statisticsRetentionDaysInfo),
          trailing: DropdownMenu(
            width: SettingsViewModel.dropdownWidth,
            inputDecorationTheme: SettingsViewModel.dropdownDecoration,
            selectOnly: true,
            dropdownMenuEntries: [
              for (var days in StatisticsStatus.retentionDayChoices)
                DropdownMenuEntry(value: days, label: locales.daysCount(days)),
            ],
            initialSelection: status.retentionDays,
            onSelected: (value) {
              if (value != null) {
                vm.updateStatisticsSetting(
                  StatisticsService.retentionDaysSettingKey,
                  value,
                );
              }
            },
          ),
        ),
        ListTile(
          leading: const Icon(Symbols.date_range),
          title: Text(locales.statisticsYears),
          trailing: DropdownMenu(
            width: SettingsViewModel.dropdownWidth,
            inputDecorationTheme: SettingsViewModel.dropdownDecoration,
            selectOnly: true,
            dropdownMenuEntries: [
              for (var years in StatisticsStatus.yearChoices)
                DropdownMenuEntry(
                  value: years,
                  label: locales.yearsCount(years),
                ),
            ],
            initialSelection: status.years,
            onSelected: (value) {
              if (value != null) {
                vm.updateStatisticsSetting(
                  StatisticsService.yearsSettingKey,
                  value,
                );
              }
            },
          ),
        ),
        const Divider(),
      ],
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
            width: SettingsViewModel.dropdownWidth,
            inputDecorationTheme: SettingsViewModel.dropdownDecoration,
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
