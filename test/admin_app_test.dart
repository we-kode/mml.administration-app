import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/admin_app.dart';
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
}
