import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/area_form.dart';
import 'package:mml_admin/components/forms/side_pane_layout.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/view_models/main/main.dart';
import 'package:mml_admin/view_models/main/side_pane.dart';
import 'package:mml_admin/view_models/records/overview.dart';
import 'package:mml_admin/view_models/share/overview.dart';
import 'package:provider/provider.dart';

void main() {
  late MainViewModel main;
  late SidePaneController pane;

  setUp(() {
    PermissionService.getInstance().permissions.value = AdminPermissions.all;
    main = MainViewModel();
    pane = SidePaneController();
  });

  Widget form(String name) => Material(child: Text(name));

  Future<void> show(WidgetTester tester) async {
    await main.select(RecordsViewModel.route);
    var shown = main.selectedRoute;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: main),
          ChangeNotifierProvider.value(value: pane),
        ],
        child: MaterialApp(
          home: SidePaneLayout(
            controller: pane,
            page: Consumer<MainViewModel>(
              builder: (context, vm, child) {
                if (vm.selectedRoute != shown) {
                  shown = vm.selectedRoute;
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => pane.close(),
                  );
                }
                return child!;
              },
              child: Navigator(
                key: main.pageNavigatorKey,
                onGenerateRoute: (settings) => MaterialPageRoute(
                  builder: (_) => Text('page ${settings.name}'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    pane.open<bool>(
      tester.element(find.text('page /')),
      (context) => Material(
        child: TextButton(
          onPressed: () => showAreaForm(
            context: context,
            route: ShareRulesViewModel.route,
            itemId: 'rule',
            builder: (_) => form('rule form'),
          ),
          child: const Text('open rule'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the page and the form of the item next to it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await show(tester);

    await tester.tap(find.text('open rule'));
    await tester.pumpAndSettle();

    expect(main.selectedRoute, ShareRulesViewModel.route);
    expect(find.text('page ${ShareRulesViewModel.route}'), findsOneWidget);
    expect(find.text('rule form'), findsOneWidget);
    expect(find.text('open rule'), findsNothing);
    expect(pane.openId, 'rule');
  });

  testWidgets('stays, if unsaved changes are kept', (tester) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await show(tester);
    main.confirmLeave = () async => false;

    await tester.tap(find.text('open rule'));
    await tester.pumpAndSettle();

    expect(main.selectedRoute, RecordsViewModel.route);
    expect(find.text('open rule'), findsOneWidget);
  });
}
