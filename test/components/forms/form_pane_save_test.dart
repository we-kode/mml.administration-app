import 'dart:async';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/date_time_field.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/language_field.dart';
import 'package:mml_admin/models/common/model_list.dart';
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

  testWidgets('asks before the app is closed with changes', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FormPane(
            title: 'Group',
            onSave: () {},
            child: const TextField(),
          ),
        ),
      ),
    );
    expect(await tester.binding.handleRequestAppExit(), AppExitResponse.exit);

    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'Unsaved');
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    var exit = tester.binding.handleRequestAppExit();
    await tester.pumpAndSettle();
    expect(await tester.binding.handleRequestAppExit(), AppExitResponse.cancel);
    await tester.tap(find.text(locales.cancel));
    await tester.pumpAndSettle();
    expect(await exit, AppExitResponse.cancel);
    expect(find.text('Unsaved'), findsOneWidget);

    exit = tester.binding.handleRequestAppExit();
    await tester.pumpAndSettle();
    await tester.tap(find.text(locales.discard));
    await tester.pumpAndSettle();
    expect(await exit, AppExitResponse.exit);
  });

  testWidgets('enables saving after choosing a date', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FormPane(
            title: 'Announcement',
            onSave: () {},
            child: Column(
              children: [
                const TextField(),
                DateTimeField(
                  label: 'Valid from',
                  value: DateTime(2026, 5, 4, 12),
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final button = find.byType(FilledButton);
    expect(tester.widget<FilledButton>(button).onPressed, isNull);

    await tester.tap(find.text('Valid from'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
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
              value: 'Deutsch',
              load: () async => ModelList([], 0, 0),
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
    await tester.tap(find.text('Music'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);

    tester.widget<InputChip>(find.byType(InputChip)).onDeleted!();
    await tester.pumpAndSettle();
    expect(find.byType(InputChip), findsNothing);
  });
}
