import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/storage_warning_banner.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/settings/storage_status.dart';
import 'package:mml_admin/models/settings/storage_usage.dart';
import 'package:mml_admin/services/settings/storage.dart';

void main() {
  StorageStatus status(double percent) => StorageStatus(
    storages: [
      StorageUsage(
        name: StorageUsage.records,
        totalBytes: 100,
        usedBytes: percent.toInt(),
        usedPercent: percent,
      ),
    ],
  );

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    const MaterialApp(
      locale: Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: StorageWarningBanner()),
    ),
  );

  tearDown(() => StorageService.getInstance().status.value = null);

  testWidgets('shows nothing while no storage reached the threshold', (
    tester,
  ) async {
    StorageService.getInstance().status.value = status(80);
    await pump(tester);

    expect(find.textContaining('Please extend'), findsNothing);
  });

  testWidgets('asks to extend a storage that reached the threshold', (
    tester,
  ) async {
    await pump(tester);
    expect(find.textContaining('Please extend'), findsNothing);

    StorageService.getInstance().status.value = status(95);
    await tester.pump();

    expect(
      find.text('Storage "Media" is 95 % full. Please extend the storage.'),
      findsOneWidget,
    );
  });
}
