import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/filter/wkd_search_bar.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));

  testWidgets('the clear button replaces the shortcut, the trailing widgets '
      'stay', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: Scaffold(
          body: WkdSearchBar(
            shortcut: Text('Ctrl F'),
            trailing: [Text('exclude')],
          ),
        ),
      ),
    );

    expect(find.text('Ctrl F'), findsOneWidget);
    expect(find.byTooltip(locales.clearSearch), findsNothing);

    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump();

    expect(find.text('Ctrl F'), findsNothing);
    expect(find.byTooltip(locales.clearSearch), findsOneWidget);
    expect(find.text('exclude'), findsOneWidget);
  });

  testWidgets('stands out from the surface of a dialog', (tester) async {
    Color? color(WidgetTester tester) => tester
        .widget<SearchBar>(find.byType(SearchBar))
        .backgroundColor
        ?.resolve({});
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: WkdSearchBar()),
      ),
    );
    expect(color(tester), isNull);

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Dialog(child: WkdSearchBar())),
      ),
    );
    final context = tester.element(find.byType(SearchBar));
    final colors = Theme.of(context).colorScheme;
    expect(color(tester), colors.surfaceContainerLowest);
    expect(
      tester.widget<SearchBar>(find.byType(SearchBar)).side?.resolve({})?.color,
      colors.outline,
    );
  });
}
