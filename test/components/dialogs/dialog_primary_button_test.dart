import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/dialog_primary_button.dart';

void main() {
  testWidgets('the primary action of a dialog runs with Enter', (tester) async {
    var runs = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AlertDialog(
            title: const Text('Delete?'),
            actions: [
              TextButton(onPressed: () {}, child: const Text('Cancel')),
              DialogPrimaryButton(
                label: 'Delete',
                destructive: true,
                onPressed: () => runs++,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(runs, 1);
  });
}
