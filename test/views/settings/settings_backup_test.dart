import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/manager/image_cache_manager.dart';
import 'package:mml_admin/models/backup/backup_status.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/models/settings/storage_status.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/services/settings/appearance.dart';
import 'package:mml_admin/services/settings/storage.dart';
import 'package:mml_admin/types/backup/backup_target_state.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/views/settings/settings.dart';

final Finder _toggle = find.byType(WkdSwitchTile);

void main() {
  final locales = lookupAppLocalizations(const Locale('de'));
  final backup = BackupService.getInstance().status;
  final storage = StorageService.getInstance().status;

  Future<void> open(WidgetTester tester, String category) async {
    FlutterSecureStorage.setMockInitialValues({});
    var folder = Directory.systemTemp.createTempSync('mml_admin_test');
    addTearDown(() {
      folder.deleteSync(recursive: true);
      backup.value = null;
      storage.value = null;
    });
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => folder.path,
    );
    await tester.runAsync(ImageCacheManager.init);
    PermissionService.getInstance().permissions.value = const AdminPermissions(
      permissions: [Permissions.settingsBackup, Permissions.settingsStorage],
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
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
    if (find.text(category).evaluate().isNotEmpty) {
      await tester.tap(find.text(category));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('the backup is part of the upload settings', (tester) async {
    backup.value = const BackupStatus(
      state: BackupTargetState.connected,
      isSetUp: true,
      totalBytes: 400,
      freeBytes: 100,
    );
    await open(tester, locales.uploadSettings);

    expect(find.text(locales.backup), findsOneWidget);
    expect(find.text(locales.backupStateConnected), findsOneWidget);
    expect(find.textContaining('75.0 %'), findsOneWidget);
    expect(find.text(locales.backupCheck), findsNothing);
    expect(tester.widget<WkdSwitchTile>(_toggle).value, isTrue);
    expect(find.text(locales.backupNames), findsOneWidget);
  });

  testWidgets('only the reason is shown without a mounted folder', (
    tester,
  ) async {
    backup.value = const BackupStatus();
    await open(tester, locales.uploadSettings);

    expect(find.text(locales.backupStateNotConfigured), findsOneWidget);
    expect(_toggle, findsNothing);
    expect(find.text(locales.backupNames), findsNothing);
  });

  testWidgets('the backup can be turned off and on', (tester) async {
    backup.value = const BackupStatus(state: BackupTargetState.notConnected);
    await open(tester, locales.uploadSettings);

    expect(tester.widget<WkdSwitchTile>(_toggle).value, isFalse);
    expect(find.text(locales.backupUseOffInfo), findsOneWidget);
    expect(find.text(locales.backupFolder), findsNothing);
    expect(find.text(locales.backupNames), findsNothing);

    backup.value = const BackupStatus(
      state: BackupTargetState.otherFolder,
      isSetUp: true,
    );
    await tester.pumpAndSettle();
    expect(tester.widget<WkdSwitchTile>(_toggle).value, isTrue);
    expect(find.text(locales.backupStateOtherFolder), findsOneWidget);
    expect(find.text(locales.backupConnect), findsOneWidget);
  });

  testWidgets('older servers show no backup', (tester) async {
    await open(tester, locales.uploadSettings);

    expect(find.text(locales.uploadSettings), findsNothing);
  });

  testWidgets('the storage settings show the usage of the backup', (
    tester,
  ) async {
    storage.value = StorageStatus.fromJson({
      'storages': [
        {
          'name': 'Records',
          'totalBytes': 100,
          'usedBytes': 10,
          'usedPercent': 10.0,
        },
        {
          'name': 'Backup',
          'totalBytes': 400,
          'usedBytes': 300,
          'usedPercent': 75.0,
        },
      ],
      'warningThresholdPercent': 90,
    });
    await open(tester, locales.storage);

    expect(find.text(locales.storageRecords), findsOneWidget);
    expect(find.text(locales.backup), findsOneWidget);
    expect(find.textContaining('75.0 %'), findsOneWidget);
  });
}
