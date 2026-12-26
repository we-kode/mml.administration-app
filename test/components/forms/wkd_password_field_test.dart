import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/wkd_password_field.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

void main() {
  Future<void> pump(WidgetTester tester, {List<String>? changes}) {
    return tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: WkdPasswordField(
            decoration: const InputDecoration(labelText: 'Password'),
            onChanged: changes?.add,
          ),
        ),
      ),
    );
  }

  bool obscured(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText)).obscureText;

  testWidgets('hides the password until the toggle is pressed', (tester) async {
    await pump(tester);

    expect(obscured(tester), isTrue);
    expect(find.byTooltip('Show password'), findsOneWidget);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();

    expect(obscured(tester), isFalse);
    expect(find.byTooltip('Hide password'), findsOneWidget);

    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();

    expect(obscured(tester), isTrue);
  });

  testWidgets('keeps the label and reports changes', (tester) async {
    final changes = <String>[];
    await pump(tester, changes: changes);

    expect(find.text('Password'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'secret');

    expect(changes, ['secret']);
  });
}
