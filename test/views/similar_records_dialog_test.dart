import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/record.dart';
import 'package:mml_admin/views/records/similar_records_dialog.dart';

void main() {
  Future<void> show(WidgetTester tester, List<Record> records) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: SimilarRecordsDialog(
          recordId: 'r',
          title: 'Amazing Grace',
          loader: (_) async => records,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lists the similar records', (tester) async {
    await show(tester, [
      Record(recordId: 'a', title: 'Amazing Grace (live)', duration: 0),
    ]);

    expect(find.text('Amazing Grace (live)'), findsOneWidget);
  });

  testWidgets('says when no similar records exist', (tester) async {
    await show(tester, []);

    expect(find.text('No similar records found'), findsOneWidget);
  });
}
