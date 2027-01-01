import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/async_select_list_dialog.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/view_models/main/side_pane.dart';
import 'package:provider/provider.dart';

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));
  final rock = Group(id: '1', name: 'Rock');
  final jazz = Group(id: '2', name: 'Jazz');

  testWidgets('assigns the chosen entries in a modal side sheet', (
    tester,
  ) async {
    (List<String>, List<String>)? result;
    final pane = SidePaneController()..wide = true;
    addTearDown(pane.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<SidePaneController?>.value(
        value: pane,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  result = await AsyncSelectListDialog.assign<String>(
                    context,
                    title: 'Assign groups',
                    loadData: ({filter, offset, take}) async =>
                        ModelList([rock, jazz], 0, 2),
                    loadInitial: () async => ['1'],
                  ),
              child: const Text('list'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('list'));
    await tester.pumpAndSettle();

    expect(find.byType(FormPane), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(pane.isOpen, isFalse);
    expect(find.text('Assign groups'), findsOneWidget);

    await tester.tap(find.text('Jazz'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(locales.assignTo));
    await tester.pumpAndSettle();

    expect(result?.$1, ['1']);
    expect(result?.$2, ['2']);
  });
}
