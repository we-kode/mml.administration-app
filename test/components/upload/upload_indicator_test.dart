import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/upload/upload_indicator.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/backup/upload_backup.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/models/upload/upload_defaults.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/models/upload/upload_tags.dart';
import 'package:mml_admin/services/records/record.dart';
import 'package:mml_admin/services/settings/record_settings.dart';
import 'package:mml_admin/services/upload/upload.dart';

class _Valid extends RecordValidation {
  @override
  Future<bool> isValid(
    String fileName,
    File file, {
    Future<UploadDefaults> Function(
      String? genre,
      String? artist,
      String? album,
    )?
    defaults,
  }) async => true;
}

class _FakeRecordService implements RecordService, RecordSettingsService {
  @override
  Future<RecordValidation> getValidationSettings() async => _Valid();

  @override
  Future upload(
    File file,
    String fileName,
    List<String> groups, {
    UploadTags? tags,
    UploadBackup? backup,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('shows the queue and opens the upload page', (tester) async {
    var fake = _FakeRecordService();
    var service = UploadService.withDependencies(
      service: fake,
      settings: fake,
      onFailed: (_) {},
    );
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: ThemeData(extensions: const [lightStatusColors]),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            child: UploadIndicator(service: service, onOpen: () => opened++),
          ),
        ),
      ),
    );
    var locales = lookupAppLocalizations(const Locale('en'));
    expect(find.byType(IconButton), findsNothing);

    await tester.runAsync(() async {
      var folder = await Directory.systemTemp.createTemp('mml_indicator_');
      addTearDown(() => folder.delete(recursive: true));
      await File('${folder.path}/a.mp3').writeAsBytes([1]);
      await service.add([folder.path], []);
    });
    await tester.pump();

    await tester.tap(find.byTooltip(locales.uploads));
    await tester.pumpAndSettle();
    expect(find.text('a.mp3'), findsOneWidget);
    expect(find.text(locales.uploadProgress(1, 1)), findsOneWidget);

    await tester.tap(find.text(locales.uploadOpen));
    await tester.pumpAndSettle();
    expect(opened, 1);

    await tester.tap(find.byTooltip(locales.uploads));
    await tester.pumpAndSettle();
    await tester.tap(find.text(locales.uploadClear));
    await tester.pumpAndSettle();
    expect(find.byType(IconButton), findsNothing);
  });
}
