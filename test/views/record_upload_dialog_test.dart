import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/views/records/upload.dart';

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

    RecordUploadDialog.show(folderPath: null, files: ['a.mp3']);
    await tester.pump();

    expect(find.byType(RecordUploadDialog), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
  });
}
