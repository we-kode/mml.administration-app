part of 'settings.dart';

extension _SettingsCategories on _SettingsScreenState {
  List<Widget> _account(BuildContext context, SettingsViewModel vm) => [
    if (vm.user?.name case final name?)
      Padding(
        padding: const EdgeInsets.fromLTRB(
          WkdSpace.s4,
          0,
          WkdSpace.s4,
          WkdSpace.s2,
        ),
        child: _accountCard(context, vm, name),
      ),
    if (vm.canShowConnection)
      _entry(
        context,
        Symbols.qr_code_2,
        vm.locales.actualConnectionSettings,
        vm.locales.connectionSettingsInfo,
        const SettingsConnectionScreen(),
      ),
    _entry(
      context,
      Symbols.devices,
      vm.locales.sessions,
      vm.locales.sessionsInfo,
      const SessionsScreen(),
    ),
  ];

  /// Creates the card of the signed in admin with the instance and the
  /// action to change the password.
  Widget _accountCard(BuildContext context, SettingsViewModel vm, String name) {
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
                        vm.locales.actualUser,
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
                                message: vm.locales.instance,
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
                if (await _leave(context)) {
                  await vm.changePassword();
                }
              },
              icon: const Icon(Symbols.lock),
              label: Text(vm.locales.changePassword),
            ),
          ],
        ),
      ),
    );
  }

  /// Creates an entry, which opens a form with [onTap], with its [title] and
  /// a one-line [info].
  Widget _entry(
    BuildContext context,
    IconData icon,
    String title,
    String info,
    Widget form, {
    bool filledIcon = false,
    bool enabled = true,
  }) => ListTile(
    enabled: enabled,
    selected: _opened == title,
    leading: Icon(icon, fill: filledIcon ? 1 : 0),
    title: Text(title),
    subtitle: Text(info, maxLines: 1, overflow: TextOverflow.ellipsis),
    trailing: const Icon(Symbols.chevron_right),
    onTap: () => _open(context, title, form),
  );

  List<Widget> _appearance(BuildContext context, SettingsViewModel vm) => [
    ListTile(
      leading: const Icon(Symbols.contrast),
      title: Text(vm.locales.themeMode),
      subtitle: Text(vm.locales.themeModeInfo),
      trailing: SizedBox(
        width: SettingsViewModel.dropdownWidth,
        child: ListenableBuilder(
          listenable: vm.appearance,
          builder: (context, _) => SegmentedButton<ThemeMode>(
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
      subtitle: Text(vm.locales.colorsInfo),
      trailing: SectionDropdown<ColorPalette>(
        values: vm.palettes,
        selected: vm.palette,
        label: (palette) => palette.label(vm.locales),
        icon: (palette) => palette.icon(Theme.of(context).brightness),
        onSelected: vm.appearance.setPalette,
      ),
    ),
    ListTile(
      leading: const Icon(Symbols.language),
      title: Text(vm.locales.language),
      subtitle: Text(vm.locales.languageInfo),
      trailing: SectionDropdown<AppLanguage>(
        values: AppLanguage.values,
        selected: vm.appearance.language,
        label: (language) => language.label(vm.locales),
        onSelected: vm.appearance.setLanguage,
      ),
    ),
  ];

  List<Widget> _records(BuildContext context, SettingsViewModel vm) => [
    ListTile(
      leading: const Icon(Symbols.view_agenda),
      title: Text(vm.locales.grouping),
      subtitle: Text(vm.locales.groupingInfo),
      trailing: SectionDropdown<RecordGrouping>(
        values: RecordGrouping.values,
        selected: vm.grouping,
        label: (grouping) => grouping.label(vm.locales),
        onSelected: vm.setGrouping,
      ),
    ),
    // only the date and album groups have two lines to swap
    ListenableBuilder(
      listenable: vm,
      builder: (context, _) => vm.grouping == RecordGrouping.dateAndAlbum
          ? WkdSwitchTile(
              secondary: const Icon(Symbols.swap_vert),
              title: Text(vm.locales.groupAlbumFirst),
              value: vm.groupAlbumFirst,
              onChanged: vm.setGroupAlbumFirst,
            )
          : const SizedBox.shrink(),
    ),
  ];

  List<Widget> _upload(BuildContext context, SettingsViewModel vm) => [
    if (vm.canChangeCompression)
      _entry(
        context,
        Symbols.data_thresholding,
        '${vm.locales.defaults} ${vm.locales.bitrate}',
        vm.locales.defaultBitrateInfo,
        const SettingsCompressionScreen(),
        filledIcon: true,
      ),
    if (vm.canChangeCompression)
      _entry(
        context,
        Symbols.data_thresholding,
        '${vm.locales.genre} ${vm.locales.bitrates}',
        vm.locales.genreBitratesInfo,
        const SettingsGenreBitrate(),
      ),
    if (vm.canChangeUploadValidation)
      _entry(
        context,
        Symbols.rule,
        vm.locales.uploadValidation,
        vm.locales.uploadValidationInfo,
        const SettingsUploadValidationScreen(),
      ),
    if (vm.backup case var backup?) ...[
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s4),
        child: FormSectionTitle(vm.locales.backup),
      ),
      ..._backup(context, vm, backup),
    ],
  ];

  List<Widget> _share(BuildContext context, SettingsViewModel vm) => [
    _entry(
      context,
      Symbols.share,
      vm.locales.shareSettings,
      vm.locales.shareSettingsInfo,
      const SettingsShareScreen(),
    ),
    if (vm.canShare)
      _entry(
        context,
        Symbols.link,
        vm.locales.shareMyLinks,
        vm.locales.shareMyLinksInfo,
        const ShareLinksScreen(),
      ),
  ];

  List<Widget> _sync(SettingsViewModel vm) => [
    ListTile(
      leading: const Icon(Symbols.history),
      title: Text(vm.locales.auditRetention),
      subtitle: Text(vm.locales.auditRetentionInfo),
      trailing: SectionDropdown<int>(
        values: AuditRetention.allowedDays,
        selected: vm.auditRetentionDays,
        label: (days) => _retentionLabel(vm.locales, days),
        enabled: vm.canChangeFederation,
        onSelected: vm.updateAuditRetention,
      ),
    ),
  ];

  List<Widget> _ai(
    BuildContext context,
    SettingsViewModel vm,
    AiStatus status,
  ) => [
    WkdSwitchTile(
      secondary: const Icon(Symbols.auto_awesome),
      title: Text(vm.locales.aiEnabled),
      subtitle: Text(vm.locales.aiEnabledInfo),
      value: status.enabled,
      onChanged: (value) async {
        if (await _leave(context)) {
          await vm.updateAiEnabled(value);
        }
      },
    ),
    _entry(
      context,
      Symbols.tune,
      vm.locales.aiProcessing,
      vm.locales.aiProcessingInfo,
      const SettingsAiScreen(),
      enabled: status.enabled,
    ),
  ];

  List<Widget> _statistics(SettingsViewModel vm, StatisticsStatus status) {
    var locales = vm.locales;
    return [
      WkdSwitchTile(
        secondary: const Icon(Symbols.monitoring),
        title: Text(locales.statisticsEnabled),
        subtitle: Text(locales.statisticsEnabledInfo),
        value: status.enabled,
        onChanged: (value) => vm.updateStatisticsSetting(
          StatisticsService.enabledSettingKey,
          value,
        ),
      ),
      ListTile(
        leading: const Icon(Symbols.calendar_month),
        title: Text(locales.statisticsRetentionDays),
        subtitle: Text(locales.statisticsRetentionDaysInfo),
        trailing: SectionDropdown<int>(
          values: StatisticsStatus.retentionDayChoices,
          selected: status.retentionDays,
          label: locales.daysCount,
          onSelected: (value) => vm.updateStatisticsSetting(
            StatisticsService.retentionDaysSettingKey,
            value,
          ),
        ),
      ),
      ListTile(
        leading: const Icon(Symbols.date_range),
        title: Text(locales.statisticsYears),
        subtitle: Text(locales.statisticsYearsInfo),
        trailing: SectionDropdown<int>(
          values: StatisticsStatus.yearChoices,
          selected: status.years,
          label: locales.yearsCount,
          onSelected: (value) => vm.updateStatisticsSetting(
            StatisticsService.yearsSettingKey,
            value,
          ),
        ),
      ),
    ];
  }

  List<Widget> _storage(
    BuildContext context,
    SettingsViewModel vm,
    StorageStatus status,
  ) {
    var colors = Theme.of(context).colorScheme;
    return [
      for (var storage in status.storages)
        _storageTile(vm.locales, colors, storage, status),
      ListTile(
        leading: const Icon(Symbols.notification_important),
        title: Text(vm.locales.storageWarningThreshold),
        subtitle: Text(vm.locales.storageWarningThresholdInfo),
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
    ];
  }

  List<Widget> _backup(
    BuildContext context,
    SettingsViewModel vm,
    BackupStatus status,
  ) => [
    if (status.state != BackupTargetState.notConfigured)
      WkdSwitchTile(
        secondary: const Icon(Symbols.backup),
        title: Text(vm.locales.backupUse),
        subtitle: Text(
          status.isSetUp
              ? vm.locales.backupUseInfo
              : vm.locales.backupUseOffInfo,
        ),
        value: status.isSetUp,
        onChanged: vm.connectingBackup ? null : vm.updateBackupEnabled,
      ),
    if (status.isSetUp ||
        status.state == BackupTargetState.notConfigured ||
        vm.backupProblem != null)
      _backupFolder(vm, status),
    if (status.isSetUp)
      _entry(
        context,
        Symbols.folder_managed,
        vm.locales.backupNames,
        vm.locales.backupNamesInfo,
        const SettingsBackupRuleScreen(),
      ),
  ];

  /// Shows the state and the usage of the backup folder and, if it cannot be
  /// used, the button to check it again.
  Widget _backupFolder(SettingsViewModel vm, BackupStatus status) {
    var state = vm.backupProblem ?? status.state;
    var isConnected = state == BackupTargetState.connected;
    return ListTile(
      leading: const Icon(Symbols.hard_drive),
      title: Text(vm.locales.backupFolder),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: WkdSpace.s1,
        children: [
          InlineStatus(text: state.message(vm.locales), kind: state.kind),
          if (isConnected && status.totalBytes != null)
            _usage(
              vm.locales,
              status.totalBytes! - (status.freeBytes ?? 0),
              status.totalBytes!,
            ),
        ],
      ),
      trailing: isConnected || !status.isSetUp
          ? null
          : FilledButton.tonal(
              onPressed: vm.connectingBackup ? null : vm.connectBackup,
              child: Text(
                state == BackupTargetState.otherFolder
                    ? vm.locales.backupConnect
                    : vm.locales.backupCheck,
              ),
            ),
    );
  }

  Widget _usage(AppLocalizations locales, int used, int total, {Color? color}) {
    var share = total == 0 ? 0.0 : used / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: WkdSpace.s1),
        LinearProgressIndicator(value: share, color: color),
        const SizedBox(height: WkdSpace.s1),
        Text(
          locales.storageUsage(
            _formatBytes(used),
            _formatBytes(total),
            (share * 100).toStringAsFixed(1),
          ),
        ),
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
      subtitle: _usage(
        locales,
        storage.usedBytes,
        storage.totalBytes,
        color: isFull ? colors.error : null,
      ),
    );
  }

  List<Widget> _cache(SettingsViewModel vm) => [
    ListTile(
      leading: const Icon(Symbols.avg_pace),
      title: Text(vm.locales.cacheRemoveTime),
      subtitle: Text(vm.locales.cacheRemoveTimeInfo),
      trailing: SectionDropdown<int>(
        values: const [7, 30, 365, 3650],
        selected: vm.cacheManager.durationLimit,
        label: (days) => switch (days) {
          7 => vm.locales.cacheRangeWeek,
          30 => vm.locales.cacheRangeMonth,
          365 => vm.locales.cacheRangeYear,
          _ => vm.locales.cacheRangeNever,
        },
        onSelected: (days) => vm.updateCacheLimits(duration: days),
      ),
    ),
    Padding(
      padding: const EdgeInsets.all(WkdSpace.s4),
      child: ValueListenableBuilder<double>(
        valueListenable: vm.cacheManager.cacheSizeMB,
        builder: (context, size, _) => FilledButton.tonalIcon(
          onPressed: vm.clearCache,
          icon: const Icon(Symbols.delete_sweep),
          label: Text(
            '${vm.locales.cacheRemove} (${size.toStringAsFixed(2)} MB)',
          ),
        ),
      ),
    ),
  ];

  List<Widget> _shortcuts(BuildContext context, SettingsViewModel vm) {
    var locales = vm.locales;
    var control = ShortcutKeys.primary(locales);
    var alt = ShortcutKeys.alt;
    Widget row(String label, List<String> keys) =>
        ListTile(title: Text(label), trailing: KeyHint(keys.join(' ')));
    Widget section(String title, List<Widget> rows) => Padding(
      padding: const EdgeInsets.fromLTRB(
        WkdSpace.s4,
        0,
        WkdSpace.s4,
        WkdSpace.s4,
      ),
      child: Card.outlined(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: WkdSpace.s2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s4),
                child: FormSectionTitle(title),
              ),
              ...rows,
            ],
          ),
        ),
      ),
    );

    return [
      section(locales.shortcutsGeneral, [
        row(locales.shortcutSearch, [control, 'F']),
        row(locales.shortcutSettings, [control, alt, 'S']),
        row(locales.shortcutArea, [alt, '1…4']),
        row(locales.registerClient, [control, alt, 'R']),
        row(locales.uploadFiles, [control, alt, 'U']),
        row(locales.uploadFolder, [control, alt, 'D']),
      ]),
      section(locales.shortcutsList, [
        row(locales.shortcutMove, ['↑', '↓']),
        row(locales.shortcutOpen, [ShortcutKeys.enter]),
        row(locales.shortcutNew, [control, 'N']),
        row(locales.shortcutDelete, [ShortcutKeys.delete(locales)]),
        row(locales.shortcutReload, ['F5']),
      ]),
      section(locales.shortcutsForm, [
        row(locales.shortcutSave, [control, 'S']),
        row(locales.shortcutClose, [ShortcutKeys.escape]),
      ]),
    ];
  }

  List<Widget> _info(BuildContext context, SettingsViewModel vm) => [
    ListTile(
      leading: const Icon(Symbols.new_releases),
      title: Text(SettingsViewModel.version),
      subtitle: Text(vm.locales.versionInfo),
    ),
    _entry(
      context,
      Symbols.license,
      vm.locales.licenses,
      vm.locales.licensesInfo,
      const LicensesScreen(),
    ),
  ];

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
