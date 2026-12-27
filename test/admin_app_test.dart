import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/admin_app.dart';
import 'package:mml_admin/components/filter/filter_tag_bar.dart';
import 'package:mml_admin/view_models/records/overview.dart';

void main() {
  Finder waitCursor() => find.byWidgetPredicate(
    (widget) =>
        widget is MouseRegion && widget.cursor == SystemMouseCursors.wait,
  );

  testWidgets('shows the busy cursor above dialogs while picking', (
    tester,
  ) async {
    addTearDown(() => RecordsViewModel.isPicking.value = false);
    await tester.pumpWidget(
      const MaterialApp(builder: AdminApp.buildRoot, home: Text('home')),
    );
    showDialog<void>(
      context: tester.element(find.text('home')),
      builder: (_) => const Text('dialog'),
    );
    await tester.pumpAndSettle();
    expect(waitCursor(), findsNothing);

    RecordsViewModel.isPicking.value = true;
    await tester.pump();
    expect(waitCursor(), findsOneWidget);
    final cursorTop = tester.getTopLeft(waitCursor());
    expect(cursorTop, Offset.zero);
    expect(
      tester
          .hitTestOnBinding(tester.getCenter(find.text('dialog')))
          .path
          .first
          .target,
      tester.renderObject(waitCursor()),
    );

    RecordsViewModel.isPicking.value = false;
    await tester.pump();
    expect(waitCursor(), findsNothing);
    expect(find.text('dialog'), findsOneWidget);
  });

  testWidgets('selects text by dragging the mouse over a long text', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'A long title ' * 20);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          final root = const AdminApp().build(context) as ListenableBuilder;
          final app = root.builder(context, null) as MaterialApp;
          return MaterialApp(
            scrollBehavior: app.scrollBehavior,
            home: Scaffold(body: TextField(controller: controller)),
          );
        },
      ),
    );
    final field = tester.getRect(find.byType(TextField));

    final mouse = await tester.startGesture(
      field.centerLeft + const Offset(200, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    for (var i = 0; i < 5; i++) {
      await mouse.moveBy(const Offset(-30, 0));
      await tester.pump();
    }
    await mouse.up();
    await tester.pumpAndSettle();

    expect(controller.selection.isCollapsed, isFalse);
  });

  testWidgets('scrolls a filter bar by dragging the mouse', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FilterTagBar(
            tags: [for (var i = 0; i < 40; i++) Text('Filter $i')],
          ),
        ),
      ),
    );
    final before = tester.getTopLeft(find.text('Filter 0')).dx;

    await tester.drag(
      find.text('Filter 3'),
      const Offset(-150, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('Filter 0')).dx, lessThan(before));
  });
}
