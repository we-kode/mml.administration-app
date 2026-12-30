import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/language_field.dart';
import 'package:mml_admin/components/forms/tag_field.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/library/artist.dart';
import 'package:mml_admin/models/library/language.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: Column(
      children: [
        child,
        const TextField(key: Key('next')),
      ],
    ),
  ),
);

ModelList _artists(Iterable<String> names) =>
    ModelList([for (var name in names) Artist(name: name)], 0, names.length);

Future<ModelList> _choirs(String text) async => _artists(
  [
    'Bach Choir',
    'Bach Orchestra',
    'City Choir',
  ].where((name) => name.toLowerCase().contains(text.toLowerCase())),
);

void main() {
  group('tag', () {
    late List<String> changes;
    late int submits;

    setUp(() {
      changes = [];
      submits = 0;
    });

    Future<void> pump(
      WidgetTester tester, {
      String? value,
      Future<ModelList> Function(String text) load = _choirs,
      bool enabled = true,
    }) => tester.pumpWidget(
      _app(
        TagField(
          label: 'Artist',
          value: value,
          load: load,
          enabled: enabled,
          onChanged: changes.add,
          onSubmitted: () => submits++,
        ),
      ),
    );

    final field = find.byType(TextFormField);
    String text(WidgetTester tester) =>
        tester.widget<TextFormField>(field).controller!.text;

    Future<void> type(WidgetTester tester, String value) async {
      await tester.enterText(field, value);
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
    }

    for (final key in [LogicalKeyboardKey.tab, LogicalKeyboardKey.enter]) {
      testWidgets('takes the only suggestion with ${key.keyLabel}', (
        tester,
      ) async {
        await pump(tester);
        await type(tester, 'city');
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle(const Duration(milliseconds: 300));

        expect(text(tester), 'City Choir');
        expect(changes.last, 'City Choir');
        expect(submits, 0);
        expect(find.byType(ListView), findsNothing);
      });
    }

    testWidgets('keeps the text with several suggestions', (tester) async {
      await pump(tester);
      await type(tester, 'bach');
      expect(find.text('Bach Choir'), findsOneWidget);
      expect(find.text('City Choir'), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(text(tester), 'bach');
      expect(find.byType(ListView), findsNothing);
    });

    testWidgets('chooses with the arrow keys and the mouse', (tester) async {
      await pump(tester);
      await type(tester, 'bach');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(text(tester), 'Bach Orchestra');

      await type(tester, 'bach');
      await tester.tap(find.text('Bach Choir'));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      expect(text(tester), 'Bach Choir');
      expect(find.byType(ListView), findsNothing);
    });

    testWidgets('keeps a new value after escape', (tester) async {
      await pump(tester);
      await type(tester, 'City');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(find.byType(ListView), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(text(tester), 'City');
      expect(changes, ['City']);
    });

    testWidgets('saves with enter without a highlighted suggestion', (
      tester,
    ) async {
      await pump(tester);
      await type(tester, 'New artist');
      await tester.testTextInput.receiveAction(TextInputAction.done);

      expect(submits, 1);
      expect(changes.last, 'New artist');
    });

    testWidgets('does not replace a known value by a longer one', (
      tester,
    ) async {
      await pump(
        tester,
        load: (text) async => _artists(['Bach', 'Bach Choir']),
      );
      await type(tester, 'Bach');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(text(tester), 'Bach');
    });

    testWidgets('ignores outdated answers and errors', (tester) async {
      final answers = <String, Completer<ModelList>>{};
      await pump(tester, load: (text) => (answers[text] = Completer()).future);
      await type(tester, 'ba');
      await type(tester, 'city');
      answers['city']!.complete(_artists(['City Choir']));
      await tester.pump();
      answers['ba']!.complete(_artists(['Bach Choir']));
      await tester.pump();
      expect(find.text('City Choir'), findsOneWidget);
      expect(find.text('Bach Choir'), findsNothing);

      await type(tester, 'x');
      answers['x']!.completeError(Exception('offline'));
      await tester.pumpAndSettle();
      expect(find.byType(ListView), findsNothing);
      expect(text(tester), 'x');
    });

    testWidgets('a pending search does not take an old suggestion', (
      tester,
    ) async {
      await pump(tester);
      await type(tester, 'city');
      await tester.enterText(field, 'city hall');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle(const Duration(milliseconds: 300));

      expect(text(tester), 'city hall');
    });

    testWidgets('shows a value which can not be changed', (tester) async {
      await pump(tester, value: 'Bach', enabled: false);

      expect(text(tester), 'Bach');
      expect(tester.widget<TextFormField>(field).enabled, isFalse);
    });
  });

  group('languages', () {
    late List<String?> changes;

    setUp(() => changes = []);

    final field = find.descendant(
      of: find.byType(LanguageField),
      matching: find.byType(TextField),
    );

    Future<void> pump(
      WidgetTester tester, {
      String? value,
      bool enabled = true,
      Locale locale = const Locale('en'),
    }) => tester.pumpWidget(
      _app(
        locale: locale,
        LanguageField(
          label: 'Language',
          value: value,
          load: () async => ModelList([Language(name: 'Ukrainisch')], 0, 1),
          enabled: enabled,
          onChanged: changes.add,
        ),
      ),
    );

    Future<void> choose(WidgetTester tester, String text) async {
      await tester.enterText(field, text);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }

    List<String> chips(WidgetTester tester) => [
      for (final chip in tester.widgetList<InputChip>(find.byType(InputChip)))
        (chip.label as Text).textSpan!.toPlainText(),
    ];

    testWidgets('suggests music, unknown and used languages first', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(field);
      await tester.pumpAndSettle();

      double top(String name) => tester.getTopLeft(find.text(name)).dy;
      expect(top('Music'), lessThan(top('Unknown')));
      expect(top('Unknown'), lessThan(top('Ukrainian')));
      expect(top('Ukrainian'), lessThan(top('Abkhazian')));
    });

    testWidgets('adds several languages by name, code and other names', (
      tester,
    ) async {
      await pump(tester);
      await choose(tester, 'russian');
      await choose(tester, 'de');
      await choose(tester, 'украинский');

      expect(chips(tester), ['🇷🇺 Russian', '🇩🇪 German', '🇺🇦 Ukrainian']);
      expect(changes.last, 'Russisch/Deutsch/Ukrainisch');
    });

    testWidgets('finds music as instrumental in German', (tester) async {
      await pump(tester, locale: const Locale('de'));
      await tester.pumpAndSettle();
      await choose(tester, 'Instrumental');

      expect(chips(tester), ['🎻 Musik']);
      expect(changes, ['Musik']);
    });

    testWidgets('does not combine music and unknown', (tester) async {
      await pump(tester, value: 'Deutsch/Russisch');
      await choose(tester, 'instrumental');
      expect(changes.last, 'Musik');
      await choose(tester, 'unknown');
      expect(changes.last, 'Unbekannt');
      await choose(tester, 'german');
      expect(changes.last, 'Deutsch');
    });

    testWidgets('arranges the languages in a row until it is full', (
      tester,
    ) async {
      await pump(tester, value: 'Deutsch/Russisch/Ukrainisch');
      double top(int index) =>
          tester.getTopLeft(find.byType(InputChip).at(index)).dy;
      expect(top(1), top(0));
      expect(top(2), top(0));
      expect(
        tester.getCenter(field).dy,
        closeTo(tester.getCenter(find.byType(InputChip).first).dy, 1),
      );

      tester.view.physicalSize = const Size(330, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpAndSettle();
      expect(top(2), greaterThan(top(0)));
    });

    testWidgets('takes no free text', (tester) async {
      await pump(tester);
      await choose(tester, 'Klingon');

      expect(tester.widget<TextField>(field).controller!.text, isEmpty);
      expect(changes, isEmpty);
    });

    testWidgets('keeps unsupported languages until they are removed', (
      tester,
    ) async {
      await pump(tester, value: 'Klingon; German');
      expect(chips(tester), ['🏁 Klingon', '🇩🇪 German']);
      expect(changes, isEmpty);

      for (final expected in ['Deutsch', null]) {
        tester.widget<InputChip>(find.byType(InputChip).first).onDeleted!();
        await tester.pumpAndSettle();
        expect(changes.last, expected);
      }
      expect(changes, ['Deutsch', null]);
    });

    testWidgets('can not be changed when it is disabled', (tester) async {
      await pump(tester, value: 'Deutsch', enabled: false);

      expect(field, findsNothing);
      expect(
        tester.widget<InputChip>(find.byType(InputChip)).onDeleted,
        isNull,
      );
    });

    testWidgets('escape closes the list before the form', (tester) async {
      var closed = 0;
      await tester.pumpWidget(
        _app(
          Expanded(
            child: FormPane(
              title: 'Record',
              onSave: () {},
              onClose: () => closed++,
              child: LanguageField(
                label: 'Language',
                value: null,
                load: () async => ModelList([], 0, 0),
                onChanged: changes.add,
              ),
            ),
          ),
        ),
      );
      await tester.tap(field);
      await tester.pumpAndSettle();
      expect(find.byType(ListView), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(ListView), findsNothing);
      expect(closed, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(closed, 1);
    });
  });
}
