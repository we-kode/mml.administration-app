import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/section_dropdown.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

void main() {
  testWidgets('shows the selected value in a new language', (tester) async {
    final locale = ValueNotifier(const Locale('en'));
    addTearDown(locale.dispose);
    await tester.pumpWidget(
      ValueListenableBuilder<Locale>(
        valueListenable: locale,
        builder: (context, value, _) => MaterialApp(
          locale: value,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => SectionDropdown<int>(
                values: const [0],
                selected: 0,
                label: (_) => AppLocalizations.of(context)!.reload,
                onSelected: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    String shown() =>
        tester.widget<TextField>(find.byType(TextField)).controller!.text;
    expect(shown(), 'Reload');

    locale.value = const Locale('de');
    await tester.pumpAndSettle();

    expect(shown(), 'Neu laden');
  });

  testWidgets('shows the icon of the selected value and can be disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SectionDropdown<int>(
            values: const [1, 2],
            selected: 2,
            label: (value) => '$value',
            icon: (value) => Icon(value == 2 ? Icons.star : Icons.circle),
            enabled: false,
            onSelected: (_) {},
          ),
        ),
      ),
    );

    final menu = tester.widget<DropdownMenu<int>>(
      find.byType(DropdownMenu<int>),
    );
    expect((menu.leadingIcon as Icon).icon, Icons.star);
    expect(menu.enabled, isFalse);
  });
}
