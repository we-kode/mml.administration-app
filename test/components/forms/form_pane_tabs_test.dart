import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/view_only.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));

  Future<GlobalKey<FormState>> show(
    WidgetTester tester, {
    bool stepped = false,
    void Function()? onSave,
  }) async {
    final form = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Form(
            key: form,
            child: FormPane(
              title: 'Livestream',
              stepped: stepped,
              onSave: onSave ?? () => form.currentState!.validate(),
              tabs: [
                (const Tab(text: 'General'), const Text('first')),
                (
                  const Tab(text: 'Source'),
                  TextFormField(
                    validator: (value) =>
                        (value ?? '').isEmpty ? 'Enter an address' : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return form;
  }

  testWidgets('validates the fields of hidden tabs', (tester) async {
    final form = await show(tester);

    expect(form.currentState!.validate(), isFalse);
  });

  FilledButton saveButton(WidgetTester tester, String label) =>
      tester.widget<FilledButton>(
        find.ancestor(
          of: find.text(label),
          matching: find.byType(FilledButton),
        ),
      );

  String saveTooltip(WidgetTester tester, String label) => tester
      .widget<Tooltip>(
        find.ancestor(of: find.text(label), matching: find.byType(Tooltip)),
      )
      .message!;

  testWidgets('saving needs a changed value, not a click', (tester) async {
    await show(tester);
    await tester.tap(find.text('Source'));
    await tester.pumpAndSettle();

    expect(saveButton(tester, locales.save).onPressed, isNull);
    expect(saveTooltip(tester, locales.save), 'Enter an address');

    await tester.tap(find.byType(TextFormField));
    await tester.pump();

    expect(saveButton(tester, locales.save).onPressed, isNull);

    await tester.enterText(find.byType(TextFormField), 'https://radio');
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();

    expect(saveButton(tester, locales.save).onPressed, isNotNull);
  });

  testWidgets('names the invalid field instead of saving', (tester) async {
    await show(tester);
    await tester.tap(find.text('Source'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'https://radio');
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '');
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();

    expect(saveButton(tester, locales.save).onPressed, isNull);
    expect(saveTooltip(tester, locales.save), 'Enter an address');
  });

  testWidgets('leads through the tabs before saving when stepped', (
    tester,
  ) async {
    var saved = 0;
    await show(tester, stepped: true, onSave: () => saved++);

    await tester.tap(find.text(locales.next));
    await tester.pumpAndSettle();

    expect(saved, 0);
    expect(find.text(locales.save), findsOneWidget);

    await tester.tap(find.byType(TextFormField));
    await tester.pump();
    await tester.enterText(find.byType(TextFormField), 'https://radio');
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    await tester.tap(find.text(locales.save));
    await tester.pumpAndSettle();

    expect(saved, 1);
  });

  testWidgets('stays on a step with an invalid field', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Form(
            child: FormPane(
              title: 'Livestream',
              stepped: true,
              onSave: () {},
              tabs: [
                (
                  const Tab(text: 'General'),
                  TextFormField(
                    validator: (value) =>
                        (value ?? '').isEmpty ? 'Enter a name' : null,
                  ),
                ),
                (const Tab(text: 'Source'), const Text('second')),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text(locales.next));
    await tester.pumpAndSettle();

    expect(find.text('Enter a name'), findsOneWidget);
    expect(find.text(locales.next), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Radio');
    await tester.tap(find.text(locales.next));
    await tester.pumpAndSettle();

    expect(find.text(locales.save), findsOneWidget);
  });
  testWidgets('switching a view of the form does not enable saving', (
    tester,
  ) async {
    var mode = 0;
    final first = TextEditingController(text: 'prepared');
    final second = TextEditingController(text: 'raw');
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FormPane(
            title: 'Record',
            onSave: () {},
            child: StatefulBuilder(
              builder: (context, setState) => Column(
                children: [
                  ViewOnly(
                    child: SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 0, label: Text('Prepared')),
                        ButtonSegment(value: 1, label: Text('Raw')),
                      ],
                      selected: {mode},
                      onSelectionChanged: (value) =>
                          setState(() => mode = value.first),
                    ),
                  ),
                  for (var (index, controller) in [(0, first), (1, second)])
                    Visibility(
                      visible: mode == index,
                      maintainState: true,
                      child: TextField(controller: controller),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Raw'));
    await tester.pumpAndSettle();

    expect(find.text('raw'), findsOneWidget);
    expect(saveButton(tester, locales.save).onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'edited');
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();

    expect(saveButton(tester, locales.save).onPressed, isNotNull);
  });
  testWidgets('a form without required change saves at once, like the '
      'upload with its default groups', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FormPane(
            title: 'Upload',
            requireChange: false,
            onSave: () {},
            child: CheckboxListTile(
              value: true,
              onChanged: (_) {},
              title: const Text('Default'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(saveButton(tester, locales.save).onPressed, isNotNull);
  });
  testWidgets('own steps show the action in the bar at the bottom', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FormPane(
            title: 'Invitation',
            requireChange: false,
            saveLabel: 'Create',
            steps: const ['Validity', 'Code'],
            onSave: () {},
            child: const Text('content'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Validity'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Create')).dy,
      greaterThan(tester.getTopLeft(find.text('content')).dy),
    );
  });

  testWidgets('the result of an own step closes without asking to discard', (
    tester,
  ) async {
    var step = 0;
    var closed = 0;
    late StateSetter setStep;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              setStep = setState;
              return FormPane(
                title: 'Share',
                requireChange: false,
                steps: const ['Options', 'Link'],
                currentStep: step,
                onClose: () => closed++,
                onSave: () {},
                child: step == 0
                    ? TextFormField(key: const ValueKey('hours'))
                    : TextFormField(
                        key: const ValueKey('link'),
                        initialValue: 'https://server/s/abc',
                        readOnly: true,
                      ),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('hours')));
    await tester.enterText(find.byKey(const ValueKey('hours')), '24');
    await tester.pumpAndSettle();
    setStep(() => step = 1);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('${locales.cancel} (Esc)'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(closed, 1);
  });
}
