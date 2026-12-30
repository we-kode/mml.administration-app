import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/save_and_close.dart';

void main() {
  testWidgets('closes the form only after it was saved', (tester) async {
    late BuildContext form;
    late Future<bool?> result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => result = Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (context) {
                  form = context;
                  return const Text('form');
                },
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await saveAndClose(form, () async => false);
    await tester.pumpAndSettle();
    expect(find.text('form'), findsOneWidget);

    await saveAndClose(form, () async => true);
    await tester.pumpAndSettle();
    expect(find.text('form'), findsNothing);
    expect(await result, isTrue);
  });
}
