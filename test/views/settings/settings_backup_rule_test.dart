import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/backup/backup_part_dialog.dart';
import 'package:mml_admin/extensions/backup/backup_display.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/backup/backup_part.dart';
import 'package:mml_admin/models/backup/backup_preview.dart';
import 'package:mml_admin/models/backup/backup_rule.dart';
import 'package:mml_admin/models/backup/backup_settings.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/services/settings/appearance.dart';
import 'package:mml_admin/types/backup/backup_date_name.dart';
import 'package:mml_admin/types/backup/backup_part_type.dart';
import 'package:mml_admin/view_models/settings/settings_backup_rule.dart';
import 'package:mml_admin/views/settings/settings_backup_rule.dart';

class _Backups extends BackupService {
  final List<BackupRule> previews = [];
  BackupSettings? saved;

  _Backups() : super.withApi(ApiService.getInstance());

  @override
  Future<BackupSettings> settings() async => const BackupSettings(
    rule: BackupRule(
      folders: [
        [BackupPart(BackupPartType.year, digits: 4)],
      ],
      fileName: [
        BackupPart(BackupPartType.trackNumber, digits: 3),
        BackupPart.text(' '),
        BackupPart(BackupPartType.title),
      ],
      language: 'en',
    ),
  );

  @override
  Future<BackupPreview> preview(
    BackupRule rule,
    Map<String, dynamic> values,
  ) async {
    previews.add(rule);
    return BackupPreview(
      'path ${previews.length}',
      hasSimilarNames: rule.fileName.length == 1,
    );
  }

  @override
  Future<void> save(BackupSettings settings) async => saved = settings;
}

void main() {
  setUpAll(initializeDateFormatting);

  final locales = lookupAppLocalizations(const Locale('en'));
  late _Backups service;

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(700, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    service = _Backups();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppearanceService.getInstance().theme(Brightness.light),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SettingsBackupRuleScreen(
            viewModel: SettingsBackupRuleViewModel(service: service),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  }

  Future<void> save(WidgetTester tester) async {
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(find.text(locales.save));
    await tester.pumpAndSettle();
  }

  List<BackupPartType> fileName() => [
    for (var part in service.saved!.rule.fileName) part.type,
  ];

  Future<void> addPart(WidgetTester tester, Finder button, String label) async {
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, label));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the rule with a preview and saves nothing unchanged', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('path 1'), findsOneWidget);
    expect(find.text('Track number 006'), findsOneWidget);
    expect(find.text(locales.backupAddSpace), findsOneWidget);
    await save(tester);
    expect(service.saved, isNull);
  });

  testWidgets('adds, edits and removes parts', (tester) async {
    await pump(tester);
    var buttons = find.byTooltip(locales.backupAddPart);
    await addPart(tester, buttons.last, locales.backupAddText);
    await tester.enterText(find.byType(TextField), 'a/b');
    await tester.pumpAndSettle();
    expect(find.text(locales.backupInvalidChars), findsOneWidget);
    await tester.enterText(find.byType(TextField), ' - ');
    await tester.pumpAndSettle();
    await tester.tap(find.text(locales.apply));
    await tester.pumpAndSettle();
    await addPart(tester, buttons.last, locales.genre);
    await tester.tap(find.text(locales.genre));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, locales.backupFallback),
      'none',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(locales.apply));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(locales.remove).at(1));
    await save(tester);

    expect(fileName(), [
      BackupPartType.text,
      BackupPartType.title,
      BackupPartType.text,
      BackupPartType.genre,
    ]);
    expect(service.saved!.rule.fileName[2].text, ' - ');
    expect(service.saved!.rule.fileName.last.fallback, 'none');
    expect(service.previews.length, greaterThan(1));
  });

  testWidgets('adds separators directly', (tester) async {
    await pump(tester);
    var buttons = find.byTooltip(locales.backupAddPart);
    await addPart(tester, buttons.last, locales.backupAddHyphen);
    await addPart(tester, buttons.last, locales.backupAddUnderscore);
    await addPart(tester, buttons.last, locales.backupAddSpace);
    await save(tester);

    expect(service.saved!.rule.fileName.skip(3).map((part) => part.text), [
      '-',
      '_',
      ' ',
    ]);
  });

  test('all formats of a part have different examples', () {
    for (var language in ['de', 'en', 'ru', 'uk']) {
      var names = lookupAppLocalizations(Locale(language));
      for (var type in [BackupPartType.month, BackupPartType.day]) {
        var examples = [
          BackupPart(type, digits: 1).example(names),
          BackupPart(type, digits: 2).example(names),
          if (type == BackupPartType.month)
            for (var name in BackupDateName.values)
              BackupPart(type, name: name).example(names),
        ];
        expect(examples.toSet(), hasLength(examples.length));
      }
    }
  });

  testWidgets('moves parts by dragging', (tester) async {
    await pump(tester);
    await tester.timedDrag(
      find.text(locales.title),
      tester.getCenter(find.text('Track number 006')) -
          tester.getCenter(find.text(locales.title)),
      const Duration(milliseconds: 300),
    );
    await save(tester);
    expect(fileName(), [
      BackupPartType.title,
      BackupPartType.trackNumber,
      BackupPartType.text,
    ]);
  });

  testWidgets('moves parts with the keyboard', (tester) async {
    await pump(tester);
    Focus.of(tester.element(find.text(locales.title))).requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await save(tester);
    expect(fileName(), [
      BackupPartType.trackNumber,
      BackupPartType.title,
      BackupPartType.text,
    ]);
  });

  testWidgets('adds and removes folders, empty ones are not sent', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text(locales.backupAddLevel));
    await tester.pumpAndSettle();
    expect(find.text(locales.backupFolderLevel(2)), findsOneWidget);
    await tester.tap(find.byIcon(Symbols.delete).first);
    await tester.pumpAndSettle();
    expect(find.text(locales.backupFolderLevel(2)), findsNothing);
    expect(find.textContaining(locales.backupPartYear), findsNothing);
    await save(tester);

    expect(service.saved!.rule.toJson()['folders'], isEmpty);
  });

  testWidgets('needs a file name and warns of similar names', (tester) async {
    await pump(tester);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip(locales.remove).last);
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
    }
    expect(find.text(locales.backupSimilarNames), findsOneWidget);
    await tester.tap(find.byTooltip(locales.remove).last);
    await save(tester);

    expect(find.text(locales.backupPartMissing), findsOneWidget);
    expect(service.saved, isNull);
  });

  testWidgets('uses a template, whose result is shown', (tester) async {
    await pump(tester);
    await tester.tap(find.text(locales.backupUseTemplate));
    await tester.pumpAndSettle();
    var year = DateTime.now().year;
    var date = '${year % 100}0804'.padLeft(6, '0');
    for (var path in [
      '$date/$date-006_Genre.mp3',
      '$date/2/$date-006_Genre.mp3',
      '${date}02/$date-006_Genre.mp3',
      '${year}0804/${year}0804 006 Genre.mp3',
    ]) {
      expect(find.text(path), findsOneWidget);
    }
    await tester.tap(find.text(locales.backupTemplateSessions));
    await save(tester);

    expect(service.saved!.rule.folders, hasLength(2));
    expect(fileName().last, BackupPartType.genre);
  });

  testWidgets('asks for the language, only if a name is used', (tester) async {
    await pump(tester);
    expect(find.text(locales.backupNamesLanguage), findsNothing);
    await addPart(
      tester,
      find.byTooltip(locales.backupAddPart).last,
      locales.backupPartWeekday,
    );
    expect(find.text(locales.backupNamesLanguage), findsOneWidget);
    await save(tester);

    expect(service.saved!.rule.usesNames, isTrue);
  });

  test('parts keep all options', () {
    for (var type in BackupPartType.values) {
      var json = {
        'type': type.key,
        'text': 'a',
        'digits': 3,
        'name': 'Long',
        'case': 'Upper',
        'space': '_',
        'fallback': 'b',
      };
      expect(BackupPart.fromJson(json).toJson(), json);
    }
  });

  testWidgets('every type has options, which can be applied', (tester) async {
    await pump(tester);
    for (var type in BackupPartType.values) {
      var part = BackupPart(type, text: 'x');
      var result = showBackupPartDialog(
        tester.element(find.byType(SettingsBackupRuleScreen)),
        part,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(locales.apply));
      await tester.pumpAndSettle();
      expect((await result)!.type, type);
    }
  });
}
