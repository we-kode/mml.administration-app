import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/manager/image_cache_manager.dart';
import 'package:mml_admin/models/ai/ai_status.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/services/ai/ai.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/theme/wkd_theme.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/views/settings/settings.dart';

void main() {
  testWidgets('the AI settings are disabled while the AI is switched off', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    var folder = Directory.systemTemp.createTempSync('mml_admin_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => folder.path,
    );
    await tester.runAsync(ImageCacheManager.init);
    PermissionService.getInstance().permissions.value = const AdminPermissions(
      permissions: [Permissions.settingsAi],
    );
    var status = AiService.getInstance().status;
    status.value = const AiStatus(enabled: false);
    addTearDown(() => status.value = null);
    var locales = lookupAppLocalizations(const Locale('de'));

    // narrow windows show the categories first
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: wkdTheme(lightColorScheme, lightStatusColors),
        home: const SettingsScreen(),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future.delayed(Durations.short1));
      await tester.pump(Durations.medium1);
    }
    await tester.scrollUntilVisible(find.text(locales.aiNavigation), 100);
    await tester.tap(find.text(locales.aiNavigation));
    await tester.pumpAndSettle();

    ListTile entry() => tester.widget<ListTile>(
      find.widgetWithText(ListTile, locales.aiProcessing),
    );
    WkdSwitchTile toggle() => tester.widget(find.byType(WkdSwitchTile));
    expect(find.text(locales.aiEnabledInfo), findsOneWidget);
    expect(toggle().value, isFalse);
    expect(entry().enabled, isFalse);

    status.value = const AiStatus(enabled: true);
    await tester.pumpAndSettle();
    expect(toggle().value, isTrue);
    expect(entry().enabled, isTrue);
  });
}
