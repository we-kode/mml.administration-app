import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/common/router.dart';
import 'package:mml_admin/view_models/records/upload.dart';
import 'package:mml_admin/views/records/upload.dart';

class _UploadViewModel extends RecordsUploadDialogViewModel {
  final List<(List<String>, List<String>)> uploads = [];

  @override
  Future<ModelList> getGroups() async => ModelList(
    [
      Group(id: '1', name: 'Default', isDefault: true),
      Group(id: '2', name: 'Other'),
    ],
    0,
    2,
  );

  @override
  Future<void> upload(List<String> paths) async =>
      uploads.add((paths, [for (var group in selectedGroups) group.id!]));
}

void main() {
  testWidgets('shows the dialog after the calling screen was closed', (
    tester,
  ) async {
    const storage = MethodChannel(
      'plugins.it_nomads.com/flutter_secure_storage',
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      storage,
      (_) => Completer<Object?>().future,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        storage,
        null,
      ),
    );
    final nested = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: RouterService.getInstance().navigatorKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Navigator(
          key: nested,
          onGenerateRoute: (_) =>
              MaterialPageRoute(builder: (_) => const Text('records')),
        ),
      ),
    );
    nested.currentState!.pushReplacement(
      MaterialPageRoute(builder: (_) => const Text('clients')),
    );
    await tester.pumpAndSettle();
    expect(find.text('records'), findsNothing);

    RecordUploadDialog.show(['a.mp3']);
    await tester.pump();

    expect(find.byType(RecordUploadDialog), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
  });
  testWidgets('starts the upload with the default groups and closes', (
    tester,
  ) async {
    final vm = _UploadViewModel();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: RouterService.getInstance().navigatorKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: Text('page')),
      ),
    );
    showSideSheet(
      context: RouterService.getInstance().navigatorKey.currentContext!,
      builder: (_) =>
          RecordUploadDialog(paths: const ['a.mp3'], createViewModel: () => vm),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(vm.uploads, hasLength(1));
    expect(vm.uploads.single.$1, ['a.mp3']);
    expect(vm.uploads.single.$2, ['1']);
    expect(find.byType(RecordUploadDialog), findsNothing);
  });
  testWidgets(
    'dropped files, whose format is not supported, are skipped with a '
    'message instead of opening the form',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: RouterService.getInstance().navigatorKey,
          scaffoldMessengerKey: MessengerService.getInstance().snackbarKey,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: Text('page')),
        ),
      );

      RecordUploadDialog.showDropped([r'F:\Downloads\Recording 8.wma']);
      await tester.pump();

      expect(find.byType(RecordUploadDialog), findsNothing);
      expect(
        find.text(
          lookupAppLocalizations(
            const Locale('en'),
          ).uploadUnsupported('Recording 8.wma'),
        ),
        findsOneWidget,
      );
    },
  );
}
