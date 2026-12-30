import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/lists/selection_checklist.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/groups/group.dart';

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));
  final rock = Group(id: '1', name: 'Rock');
  final jazz = Group(id: '2', name: 'Jazz');

  Future<void> show(WidgetTester tester, Widget checklist) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: FormPane(title: 'Rule', onSave: () {}, child: checklist),
      ),
    ),
  );

  testWidgets('keeps the chosen items on top of the found ones', (
    tester,
  ) async {
    final filters = <String?>[];
    await show(
      tester,
      SelectionChecklist(
        search: (filter) async {
          filters.add(filter);
          return ModelList(filter == null ? [rock, jazz] : [jazz], 0, 2);
        },
        selected: [rock],
        onChanged: (_) {},
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ja');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(filters, [null, 'ja']);
    expect(find.text('Rock'), findsOneWidget);
    expect(find.text('Jazz'), findsOneWidget);
  });

  testWidgets('searching is no change of the form, choosing is', (
    tester,
  ) async {
    List<ModelBase>? chosen;
    await show(
      tester,
      SelectionChecklist(
        search: (filter) async => ModelList([rock, jazz], 0, 2),
        selected: const [],
        onChanged: (items) => chosen = items,
      ),
    );
    await tester.pumpAndSettle();
    FilledButton save() => tester.widget<FilledButton>(
      find.ancestor(
        of: find.text(locales.save),
        matching: find.byType(FilledButton),
      ),
    );

    await tester.enterText(find.byType(TextField), 'ro');
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(save().onPressed, isNull);

    await tester.tap(find.text('Jazz'));
    await tester.pumpAndSettle();

    expect(chosen?.single.getIdentifier(), '2');
    expect(save().onPressed, isNotNull);
  });
  testWidgets('takes the whole height of the form and clears its search', (
    tester,
  ) async {
    final groups = [
      for (var i = 0; i < 10; i++) Group(id: '$i', name: 'Group $i'),
    ];
    await show(
      tester,
      SelectionChecklist(
        load: () async => ModelList(groups, 0, groups.length),
        selected: const [],
        onChanged: (_) {},
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byType(ListView)).height,
      greaterThan(
        tester.view.physicalSize.height / tester.view.devicePixelRatio / 2,
      ),
    );
    expect(find.byTooltip(locales.clearSearch), findsNothing);

    await tester.enterText(find.byType(TextField), 'Group 1');
    await tester.pumpAndSettle();
    expect(find.text('Group 2'), findsNothing);

    await tester.tap(find.byTooltip(locales.clearSearch));
    await tester.pumpAndSettle();
    expect(find.text('Group 2'), findsOneWidget);
    expect(find.byTooltip(locales.clearSearch), findsNothing);
  });
  testWidgets('short lists offer the search too, with the hint below it', (
    tester,
  ) async {
    await show(
      tester,
      SelectionChecklist(
        label: 'Hint',
        load: () async => ModelList([rock, jazz], 0, 2),
        selected: const [],
        onChanged: (_) {},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(TextField)).dy,
      lessThan(tester.getTopLeft(find.text('Hint')).dy),
    );
  });
  testWidgets('tells a failed load from an empty list and loads again', (
    tester,
  ) async {
    var fail = true;
    await show(
      tester,
      SelectionChecklist(
        load: () async {
          if (fail) {
            throw Exception('400');
          }
          return ModelList([rock], 0, 1);
        },
        selected: const [],
        onChanged: (_) {},
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(locales.loadFailed), findsOneWidget);

    fail = false;
    await tester.tap(find.text(locales.reload));
    await tester.pumpAndSettle();
    expect(find.text('Rock'), findsOneWidget);
  });
}
