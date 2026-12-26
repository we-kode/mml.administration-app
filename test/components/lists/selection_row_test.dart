import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/selection_row.dart';

void main() {
  Future<Checkbox> show(
    WidgetTester tester, {
    required bool selected,
    bool partly = false,
    VoidCallback? onToggle,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: SelectionRow(
            label: 'Group',
            selected: selected,
            partly: partly,
            onToggle: onToggle,
          ),
        ),
      ),
    );
    return tester.widget<Checkbox>(find.byType(Checkbox));
  }

  testWidgets('a partly selected item has a muted check', (tester) async {
    final checkbox = await show(tester, selected: false, partly: true);

    expect(checkbox.value, isTrue);
    expect(
      checkbox.activeColor,
      Theme.of(
        tester.element(find.byType(Checkbox)),
      ).colorScheme.onSurfaceVariant,
    );
  });

  testWidgets('toggles on a tap of the row', (tester) async {
    var toggles = 0;
    await show(tester, selected: true, onToggle: () => toggles++);

    await tester.tap(find.text('Group'));

    expect(toggles, 1);
  });
}
