import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/side_pane.dart';
import 'package:mml_admin/components/forms/side_pane_layout.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/components/lists/selected_row.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/view_models/main/side_pane.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('keeps the page visible to screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = SidePaneController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Row(
            children: [
              Expanded(
                child: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => controller.open<void>(
                      context,
                      (context) => const Text('Form'),
                    ),
                    child: const Text('Page'),
                  ),
                ),
              ),
              SidePane(controller: controller),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Page'));
    await tester.pumpAndSettle();

    expect(_labels(tester), containsAll(['Form', 'Page']));
    semantics.dispose();
  });

  testWidgets('keeps the form when the window gets narrow', (tester) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = SidePaneController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<SidePaneController>.value(
        value: controller,
        child: MaterialApp(
          home: SidePaneLayout(
            controller: controller,
            page: Builder(
              builder: (context) => Align(
                alignment: Alignment.topLeft,
                child: TextButton(
                  onPressed: () => showSideSheet<void>(
                    context: context,
                    builder: (_) => const TextField(),
                  ),
                  child: const Text('Page'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Page'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Unsaved');

    for (final width in [800.0, 500.0, 1600.0]) {
      tester.view.physicalSize = Size(width, 900);
      await tester.pumpAndSettle();
      expect(find.text('Unsaved').hitTestable(), findsOneWidget);
      expect(controller.wide, width == 1600);
      expect(tester.takeException(), isNull);
    }

    tester.view.physicalSize = const Size(800, 900);
    await tester.pumpAndSettle();
    controller.close();
    await tester.pumpAndSettle();
    expect(controller.available, isFalse);
    await tester.tap(find.text('Page'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(controller.isOpen, isFalse);
  });

  group('next to a list', () {
    final locales = lookupAppLocalizations(const Locale('en'));
    late SidePaneController controller;

    Future<void> showList(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      controller = SidePaneController()..wide = true;
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        ChangeNotifierProvider<SidePaneController>.value(
          value: controller,
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Row(
              children: [
                Expanded(
                  child: AsyncListView(
                    deleteItems: null,
                    editItem: (item, _) => showSideSheet<bool>(
                      context: tester.element(find.byType(AsyncListView)),
                      builder: (context) => TextButton(
                        onPressed: () => showSideSheet<bool>(
                          context: context,
                          itemId: '40',
                          builder: (_) => const Text('Similar form'),
                        ),
                        child: Text('Form ${item.getIdentifier()}'),
                      ),
                    ),
                    loadData: ({filter, offset, take, subfilter}) async =>
                        ModelList(
                          [
                            for (var i = 0; i < 50; i++)
                              Group(id: '$i', name: 'Item $i'),
                          ],
                          0,
                          50,
                        ),
                  ),
                ),
                SidePane(controller: controller),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    List<String> marked(WidgetTester tester) => [
      for (final row in tester.widgetList<SelectedRow>(
        find.byType(SelectedRow),
      ))
        if (row.selected) (((row.child as ListTile).title as Text).data ?? ''),
    ];

    testWidgets('marks and shows the item opened from a form', (tester) async {
      await showList(tester);
      await tester.tap(find.text('Item 1'));
      await tester.pumpAndSettle();
      expect(marked(tester), ['Item 1']);
      expect(find.text('Item 40'), findsNothing);

      await tester.tap(find.text('Form 1'));
      await tester.pumpAndSettle();

      expect(find.text('Similar form'), findsOneWidget);
      expect(find.text('Item 40').hitTestable(), findsOneWidget);
      expect(marked(tester), ['Item 40']);

      controller.close();
      await tester.pumpAndSettle();
      expect(marked(tester), isEmpty);
    });

    testWidgets('keeps the mark, when the changes are kept', (tester) async {
      await showList(tester);
      await tester.tap(find.text('Item 1'));
      await tester.pumpAndSettle();
      controller.dirty.value = true;

      await tester.tap(find.text('Item 2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(locales.cancel));
      await tester.pumpAndSettle();

      expect(find.text('Form 1'), findsOneWidget);
      expect(marked(tester), ['Item 1']);
    });

    testWidgets('asks before the page is left with changes', (tester) async {
      await showList(tester);
      await tester.tap(find.text('Item 1'));
      await tester.pumpAndSettle();
      controller.dirty.value = true;
      final context = tester.element(find.byType(AsyncListView));

      var left = controller.leave(context);
      await tester.pumpAndSettle();
      await tester.tap(find.text(locales.cancel));
      await tester.pumpAndSettle();
      expect(await left, isFalse);
      expect(controller.isOpen, isTrue);

      left = controller.leave(context);
      await tester.pumpAndSettle();
      await tester.tap(find.text(locales.discard));
      await tester.pumpAndSettle();
      expect(await left, isTrue);
      expect(controller.isOpen, isFalse);
    });
  });
}

List<String> _labels(WidgetTester tester) {
  final labels = <String>[];
  bool visit(SemanticsNode node) {
    labels.add(node.label);
    node.visitChildren(visit);
    return true;
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return labels;
}
