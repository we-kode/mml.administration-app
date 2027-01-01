import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/common/router.dart';
import 'package:mml_admin/view_models/records/upload.dart';

void main() {
  testWidgets('accepts audio files and names the skipped ones', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: RouterService.getInstance().navigatorKey,
        scaffoldMessengerKey: MessengerService.getInstance().snackbarKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const Scaffold(),
      ),
    );
    expect(RecordsUploadDialogViewModel.accept(['song.mp3']), ['song.mp3']);
    await tester.pump();
    expect(find.byType(SnackBar), findsNothing);

    var accepted = RecordsUploadDialogViewModel.accept([
      'song.mp3',
      r'C:\docs\notes.txt',
    ]);
    await tester.pump();
    expect(accepted, ['song.mp3']);
    expect(find.textContaining('notes.txt'), findsOneWidget);
    expect(find.textContaining('docs'), findsNothing);
  });
}
