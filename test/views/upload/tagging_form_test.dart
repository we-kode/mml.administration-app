import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/keep_value_button.dart';
import 'package:mml_admin/components/forms/tag_field.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/manager/image_cache_manager.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/models/upload/tagging_draft.dart';
import 'package:mml_admin/models/upload/tagging_file.dart';
import 'package:mml_admin/models/upload/upload_defaults.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/records/record.dart';
import 'package:mml_admin/services/upload/tagging_session.dart';
import 'package:mml_admin/types/records/record_validation_state.dart';
import 'package:mml_admin/view_models/upload/tagging_form.dart';
import 'package:mml_admin/views/upload/tagging_form.dart';

class _FakeRecordService implements RecordService {
  UploadDefaults defaults = const UploadDefaults();

  @override
  Future<UploadDefaults> uploadDefaults(
    String? genre,
    String? artist,
    String? album,
  ) async => genre == 'Sermon' ? defaults : const UploadDefaults();

  @override
  dynamic noSuchMethod(Invocation invocation) async => ModelList([], 0, 0);
}

class _Session extends TaggingSession {
  final List<(String, TaggingDraft)> saved = [];

  _Session(RecordValidation validation)
    : super(folder: 'raw', groups: [], validation: validation) {
    files = [
      for (var name in ['1.wav', '2.wav'])
        TaggingFile(
          path: '${Directory.systemTemp.path}/$name',
          name: name,
          size: 1,
          modified: DateTime(2026),
        ),
    ];
  }

  @override
  Future<bool> save(TaggingFile file, TaggingDraft draft) async {
    saved.add((file.name, draft));
    file.processed = true;
    return true;
  }

  @override
  TaggingDraft draftOf(TaggingFile file) =>
      saved.isEmpty ? TaggingDraft() : TaggingDraft(trackNumber: 2);
}

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));
  late _FakeRecordService records;

  setUp(() => records = _FakeRecordService());

  Future<_Session> pump(
    WidgetTester tester,
    RecordValidation validation,
  ) async {
    var session = _Session(validation);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(),
        scaffoldMessengerKey: MessengerService.getInstance().snackbarKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    body: TaggingForm(
                      session: session,
                      file: session.files.first,
                      createViewModel: (session, file) =>
                          TaggingFormViewModel(session, file, service: records),
                    ),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return session;
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  /// Enters the [text] like with the keyboard, on which the form reacts.
  Future<void> enter(WidgetTester tester, Finder field, String text) async {
    await tester.enterText(field, text);
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 200));
  }

  bool canSave(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed != null;

  testWidgets('saves a file and shows the next one until all are done', (
    tester,
  ) async {
    var session = await pump(tester, RecordValidation());
    expect(find.text('1.wav'), findsOneWidget);
    expect(find.text(locales.taggingTrackMissing), findsOneWidget);
    expect(canSave(tester), isFalse);

    await enter(tester, field('${locales.trackNumber} *'), '1');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(session.saved.single.$1, '1.wav');
    expect(session.saved.single.$2.trackNumber, 1);
    expect(find.text('2.wav'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '2'), findsOneWidget);

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(session.saved, hasLength(2));
    expect(find.byType(TaggingForm), findsNothing);
    expect(find.text(locales.taggingFinished), findsOneWidget);
  });

  testWidgets('shows the rules and accepts the values the server adds', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => Directory.systemTemp.path,
    );
    await tester.runAsync(ImageCacheManager.init);
    records.defaults = const UploadDefaults(
      title: true,
      cover: true,
      coverId: 'c1',
      coverFileName: 'c1.jpg',
    );
    var session = await pump(
      tester,
      RecordValidation(
        validateTitle: RecordValidationState.required,
        validateCover: RecordValidationState.required,
        validateGenre: RecordValidationState.required,
        genres: 'Sermon,Song',
      ),
    );
    await enter(tester, field('${locales.trackNumber} *'), '1');
    expect(find.text(locales.uploadInvalidTitle), findsOneWidget);
    expect(find.text(locales.uploadInvalidCover), findsOneWidget);
    expect(find.text(locales.uploadInvalidGenre), findsOneWidget);

    await enter(tester, field('${locales.genre} *'), 'Other');
    expect(find.text(locales.uploadInvalidGenres), findsOneWidget);
    expect(canSave(tester), isFalse);

    await enter(tester, field('${locales.genre} *'), 'Sermon');

    expect(find.text(locales.uploadInvalidTitle), findsNothing);
    expect(find.text(locales.taggingTitleAi), findsOneWidget);
    expect(find.text(locales.taggingCoverAuto), findsOneWidget);
    expect(canSave(tester), isTrue);

    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(session.saved.single.$2.cover!.coverId, 'c1');
    expect(session.saved.single.$2.title, isNull);
  });

  testWidgets('entered values apply to the file chosen in the list', (
    tester,
  ) async {
    var session = await pump(tester, RecordValidation());
    await enter(tester, field(locales.title), 'Grace');

    session.selected.value = session.files.last;
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('2.wav'), findsOneWidget);
    expect(find.text('Grace'), findsOneWidget);
    await enter(tester, field('${locales.trackNumber} *'), '4');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(session.saved.single.$1, '2.wav');
    expect(session.saved.single.$2.title, 'Grace');
  });

  testWidgets('only closing asks to discard entered values', (tester) async {
    var session = await pump(tester, RecordValidation());
    await enter(tester, field(locales.title), 'Grace');

    // Leaving the page keeps the values for the file opened next.
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(session.unsaved!.title, 'Grace');
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Grace'), findsOneWidget);

    await tester.tap(find.byIcon(Symbols.close));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(FilledButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TaggingForm), findsNothing);
    expect(session.unsaved, isNull);
  });

  testWidgets('keeps values with the buttons of genre, title, language and '
      'artist', (tester) async {
    var session = await pump(tester, RecordValidation());
    expect(find.byType(KeepValueButton), findsNWidgets(4));

    await tester.tap(
      find.descendant(
        of: find.widgetWithText(TagField, locales.genre),
        matching: find.byIcon(Symbols.keep),
      ),
    );
    await tester.pumpAndSettle();

    expect(session.kept, {RecordValidationKeys.genre});
    expect(find.byTooltip(locales.taggingKept), findsOneWidget);
  });
}
