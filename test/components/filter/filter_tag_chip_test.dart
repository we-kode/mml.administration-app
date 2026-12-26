import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/filter/filter_tag_chip.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));

  Future<void> pump(WidgetTester tester, FilterTagChip chip) =>
      tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(body: Center(child: chip)),
        ),
      );

  testWidgets('an inactive filter shows only its name and opens on press', (
    tester,
  ) async {
    var pressed = 0;
    await pump(
      tester,
      FilterTagChip(
        label: 'Genre',
        icon: Symbols.genres,
        active: false,
        excluded: true,
        onPressed: () => pressed++,
        onCleared: () {},
      ),
    );

    expect(find.text('Genre'), findsOneWidget);
    expect(tester.widget<InputChip>(find.byType(InputChip)).onDeleted, isNull);
    await tester.tap(find.text('Genre'));
    expect(pressed, 1);
  });

  testWidgets('an active filter shows the exclusion and value and clears', (
    tester,
  ) async {
    var cleared = 0;
    await pump(
      tester,
      FilterTagChip(
        label: 'Genre',
        icon: Symbols.genres,
        active: true,
        excluded: true,
        value: '3',
        onPressed: () {},
        onCleared: () => cleared++,
      ),
    );

    expect(find.text('${locales.excludedTag('Genre')}: 3'), findsOneWidget);
    var chip = tester.widget<InputChip>(find.byType(InputChip));
    expect(chip.selected, isTrue);
    expect(chip.side, BorderSide.none);
    chip.onDeleted!();
    expect(cleared, 1);
  });
}
