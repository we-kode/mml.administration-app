import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/list_pill.dart';
import 'package:mml_admin/components/lists/selected_row.dart';

void main() {
  Future<BoxBorder?> border(
    WidgetTester tester, {
    required bool selected,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SelectedRow(
          selected: selected,
          child: const ListPill(text: 'Pill', color: Colors.blue),
        ),
      ),
    );
    final box = tester.widget<Container>(
      find.ancestor(of: find.text('Pill'), matching: find.byType(Container)),
    );
    return (box.decoration as BoxDecoration).border;
  }

  testWidgets('a filled pill is outlined only on a marked row', (tester) async {
    expect(await border(tester, selected: false), isNull);
    expect(await border(tester, selected: true), isNotNull);
  });
}
