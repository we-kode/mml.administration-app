import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/settings/settings_category.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/manager/image_cache_manager.dart';
import 'package:mml_admin/models/ai/ai_status.dart';
import 'package:mml_admin/models/backup/backup_status.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/models/settings/storage_status.dart';
import 'package:mml_admin/models/settings/storage_usage.dart';
import 'package:mml_admin/models/statistics/statistics_status.dart';
import 'package:mml_admin/services/ai/ai.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/services/settings/appearance.dart';
import 'package:mml_admin/services/settings/registration_settings.dart';
import 'package:mml_admin/services/settings/storage.dart';
import 'package:mml_admin/services/statistics/statistics.dart';
import 'package:mml_admin/types/backup/backup_target_state.dart';
import 'package:mml_admin/types/clients/client_confirmation.dart';
import 'package:mml_admin/types/settings/settings_category.dart';
import 'package:mml_admin/views/settings/settings.dart';

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));

  // titles of the settings, which each category shows
  final settings = {
    SettingsCategory.account: [locales.sessions],
    SettingsCategory.appearance: [
      locales.themeMode,
      locales.colors,
      locales.language,
    ],
    SettingsCategory.records: [locales.grouping, locales.groupAlbumFirst],
    SettingsCategory.upload: [locales.uploadValidation, locales.backupNames],
    SettingsCategory.share: [locales.shareSettings, locales.shareMyLinks],
    SettingsCategory.devices: [
      locales.confirmationCode,
      locales.confirmationOldApps,
    ],
    SettingsCategory.sync: [locales.auditRetention],
    SettingsCategory.ai: [locales.aiEnabled, locales.aiProcessing],
    SettingsCategory.statistics: [
      locales.statisticsEnabled,
      locales.statisticsYears,
    ],
    SettingsCategory.storage: [
      locales.storageRecords,
      locales.storageWarningThreshold,
    ],
    SettingsCategory.cache: [locales.cacheRemoveTime],
    SettingsCategory.shortcuts: [locales.shortcutsGeneral],
    SettingsCategory.info: [locales.licenses],
  };

  testWidgets('every category shows its settings', (tester) async {
    tester.view
      ..physicalSize = const Size(700, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    FlutterSecureStorage.setMockInitialValues({});
    final folder = Directory.systemTemp.createTempSync('mml_admin_test');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => folder.path,
    );
    await tester.runAsync(ImageCacheManager.init);
    PermissionService.getInstance().permissions.value = AdminPermissions.all;
    AiService.getInstance().status.value = const AiStatus(enabled: true);
    RegistrationSettingsService.getInstance().confirmation.value =
        ClientConfirmation.compare;
    StatisticsService.getInstance().status.value = StatisticsStatus(
      enabled: true,
      retentionDays: 400,
      years: 5,
    );
    StorageService.getInstance().status.value = StorageStatus(
      storages: [
        StorageUsage(
          name: StorageUsage.records,
          totalBytes: 1 << 40,
          usedBytes: 1 << 39,
          usedPercent: 50,
        ),
      ],
    );
    BackupService.getInstance().status.value = const BackupStatus(
      state: BackupTargetState.connected,
      isSetUp: true,
    );
    addTearDown(() {
      folder.deleteSync(recursive: true);
      PermissionService.getInstance().clear();
      AiService.getInstance().status.value = null;
      StatisticsService.getInstance().status.value = null;
      StorageService.getInstance().status.value = null;
      BackupService.getInstance().status.value = null;
    });
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppearanceService.getInstance().theme(Brightness.light),
        // narrow windows show the categories first
        home: const SettingsScreen(),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future.delayed(Durations.short1));
      await tester.pump(Durations.medium1);
    }

    for (var MapEntry(key: category, value: titles) in settings.entries) {
      await tester.tap(find.text(category.label(locales)));
      await tester.pumpAndSettle();

      for (var title in titles) {
        expect(find.text(title), findsWidgets, reason: '$category: $title');
      }
      await tester.tap(find.byTooltip(locales.back));
      await tester.pumpAndSettle();
    }
  });
}
