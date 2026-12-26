import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/language_field.dart';
import 'package:mml_admin/models/model_base.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));

  testWidgets('shows the progress in the save button while it saves', (
    tester,
  ) async {
    final saving = Completer<void>();
    var saves = 0;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FormPane(
            title: 'Group',
            requireChange: false,
            onSave: () {
              saves++;
              return saving.future;
            },
            child: const Text('content'),
          ),
        ),
      ),
    );
    final button = find.byType(FilledButton);
    final width = tester.getSize(button).width;

    await tester.tap(button);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    expect(tester.getSize(button).width, width);

    saving.complete();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text(locales.save), findsOneWidget);
    expect(saves, 1);
  });
  testWidgets('enables saving right after choosing an entry of a menu', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FormPane(
            title: 'Record',
            onSave: () {},
            child: LanguageField(
              label: 'Language',
              value: 'Language 01',
              load: () async => ModelList(_languages, 0, _languages.length),
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    final button = find.byType(FilledButton);
    expect(tester.widget<FilledButton>(button).onPressed, isNull);

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'Language 02').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
  });
}

/// Enough languages to make the menu scroll.
final _languages = [
  for (var i = 1; i <= 30; i++)
    _Language('Language ${i.toString().padLeft(2, '0')}'),
];

class _Language extends ModelBase {
  final String name;

  _Language(this.name);

  @override
  String getDisplayDescription() => name;

  @override
  String getIdentifier() => name;
}
