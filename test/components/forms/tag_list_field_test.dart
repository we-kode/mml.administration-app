import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/tag_list_field.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/library/genre.dart';

void main() {
  testWidgets('adds suggested and typed values once', (tester) async {
    var values = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TagListField(
            label: 'Genres',
            values: const ['Song'],
            load: (text) async => ModelList(
              [
                for (var name in ['Sermon', 'Song', 'A, B'])
                  if (name.toLowerCase().contains(text)) Genre(name: name),
              ],
              0,
              3,
            ),
            onChanged: (changed) => values = List.of(changed),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 's');
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('Sermon'), findsOneWidget);
    expect(find.text('A, B'), findsNothing);
    await tester.tap(find.text('Sermon'));
    await tester.pumpAndSettle();
    expect(values, ['Song', 'Sermon']);

    await tester.enterText(find.byType(TextField), 'song, Poem');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(values, ['Song', 'Sermon', 'Poem']);

    await tester.tap(find.byTooltip('Delete').first);
    await tester.pumpAndSettle();
    expect(values, ['Sermon', 'Poem']);
  });
}
