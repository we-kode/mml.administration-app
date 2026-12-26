import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/filter/filter_tag_bar.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/theme/wkd_theme.dart';

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));

  Future<void> pump(WidgetTester tester, FilterTagBar bar) => tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(body: bar),
    ),
  );

  testWidgets('hides the button to remove all filters without filters', (
    tester,
  ) async {
    await pump(tester, const FilterTagBar(tags: [Text('tag')]));

    expect(find.byTooltip(locales.removeAllFilters), findsNothing);
    expect(find.text('tag'), findsOneWidget);
  });

  testWidgets('shows the leading widgets, the button and then the filters', (
    tester,
  ) async {
    var cleared = 0;
    await pump(
      tester,
      FilterTagBar(
        leading: const [Text('lead')],
        tags: const [Text('tag')],
        onClear: () => cleared++,
      ),
    );

    var button = find.byTooltip(locales.removeAllFilters);
    expect(
      tester.getTopLeft(find.text('lead')).dx,
      lessThan(tester.getTopLeft(button).dx),
    );
    expect(
      tester.getTopLeft(button).dx,
      lessThan(tester.getTopLeft(find.text('tag')).dx),
    );
    await tester.tap(button);
    expect(cleared, 1);
  });

  testWidgets('keeps its height, when the button appears', (tester) async {
    Future<double> height({VoidCallback? onClear}) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: wkdTheme(darkColorScheme, darkStatusColors),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: FilterTagBar(
              onClear: onClear,
              tags: [InputChip(label: const Text('Genre'), onPressed: () {})],
            ),
          ),
        ),
      );
      return tester.getSize(find.byType(Row).first).height;
    }

    expect(await height(onClear: () {}), await height());
  });

  testWidgets('many filters scroll instead of overflowing', (tester) async {
    await pump(
      tester,
      FilterTagBar(tags: [for (var i = 0; i < 40; i++) Text('filter $i')]),
    );

    expect(tester.takeException(), isNull);
  });
}
