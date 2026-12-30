import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/sparkles_animation.dart';
import 'package:mml_admin/components/forms/ai_suggestion_button.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/side_pane.dart';
import 'package:mml_admin/components/forms/suggestion_field.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/models/ai/ai_genre_setting.dart';
import 'package:mml_admin/models/ai/ai_prompt_template.dart';
import 'package:mml_admin/models/ai/ai_settings.dart';
import 'package:mml_admin/models/ai/ai_status.dart';
import 'package:mml_admin/models/ai/ai_suggestions.dart';
import 'package:mml_admin/models/settings/genre_bitrate.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/records/record.dart';
import 'package:mml_admin/services/ai/ai.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/ai/ai_prompt_mode.dart';
import 'package:mml_admin/types/ai/ai_title_mode.dart';
import 'package:mml_admin/view_models/ai/genre_item.dart';
import 'package:mml_admin/view_models/ai/genres.dart';
import 'package:mml_admin/view_models/ai/templates.dart';
import 'package:mml_admin/view_models/records/edit.dart';
import 'package:mml_admin/view_models/settings/settings_ai.dart';
import 'package:mml_admin/views/settings/settings_ai.dart';
import 'package:mml_admin/view_models/settings/settings_genre_bitrate.dart';
import 'package:mml_admin/view_models/main/side_pane.dart';
import 'package:mml_admin/view_models/records/transcript.dart';
import 'package:mml_admin/views/ai/genre_dialog.dart';
import 'package:mml_admin/views/ai/prompt_dialog.dart';
import 'package:mml_admin/views/records/edit.dart';
import 'package:mml_admin/views/records/transcript_view.dart';
import 'package:provider/provider.dart';

Widget _app(Widget child, {bool still = false}) => MaterialApp(
  scaffoldMessengerKey: MessengerService.getInstance().snackbarKey,
  locale: const Locale('en'),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: still),
      child: Scaffold(body: child),
    ),
  ),
);

/// View model of a loaded record without requests to the server.
class _RecordViewModel extends RecordEditViewModel {
  _RecordViewModel({super.aiService});

  @override
  Future<bool> init(BuildContext context, String? recordId) async {
    locales = AppLocalizations.of(context)!;
    instance = 'own';
    record = Record(recordId: recordId, title: '250101', ownerInstance: 'own');
    title.text = '250101';
    suggestions = const AiSuggestions(title: true, language: true);
    return loadedSuccessfully = true;
  }

  @override
  Future<ModelList> getLanguages() async => ModelList([], 0, 0);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<(String, Map<String, dynamic>?)> requests;
  late List<dynamic> sent;
  late Map<String, FutureOr<dynamic>> answers;
  late CancelToken? token;
  late AiService service;

  setUp(() {
    PermissionService.getInstance().permissions.value = AdminPermissions.all;
    requests = [];
    sent = [];
    answers = {};
    token = null;
    service = AiService.test((
      path, {
      data,
      queryParameters,
      cancelToken,
      options,
    }) async {
      requests.add((path, queryParameters));
      sent.add(data);
      token = cancelToken ?? token;
      var request = RequestOptions(path: path);
      if (!answers.containsKey(path)) {
        throw DioException(
          requestOptions: request,
          response: Response(requestOptions: request, statusCode: 404),
        );
      }
      return Response(requestOptions: request, data: await answers[path]);
    });
  });

  group('button', () {
    Widget button({required bool busy, VoidCallback? onPressed}) =>
        AiSuggestionButton(
          tooltip: 'Suggest',
          busyTooltip: 'Working',
          busy: busy,
          onPressed: onPressed ?? () {},
        );

    testWidgets('shows an animation instead of the icon while busy', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(
        _app(button(busy: false, onPressed: () => presses++)),
      );
      await tester.tap(find.byIcon(Symbols.auto_awesome));
      var size = tester.getSize(find.byType(IconButton));
      expect(presses, 1);
      expect(find.byTooltip('Suggest'), findsOneWidget);

      await tester.pumpWidget(
        _app(button(busy: true, onPressed: () => presses++)),
      );
      await tester.tap(find.byType(IconButton), warnIfMissed: false);
      expect(find.byIcon(Symbols.auto_awesome), findsNothing);
      expect(find.byType(SparklesAnimation), findsOneWidget);
      expect(tester.hasRunningAnimations, isTrue);
      expect(find.byTooltip('Working'), findsOneWidget);
      expect(tester.getSize(find.byType(IconButton)), size);
      expect(presses, 1);
    });

    testWidgets('shows still sparkles if animations are disabled', (
      tester,
    ) async {
      await tester.pumpWidget(_app(button(busy: true), still: true));

      expect(find.byType(SparklesAnimation), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('record', () {
    const base = '/media/ai/suggestions/id';
    late RecordEditViewModel vm;

    setUp(() {
      vm = RecordEditViewModel(aiService: service)
        ..locales = lookupAppLocalizations(const Locale('en'))
        ..instance = 'own'
        ..record = Record(
          recordId: 'id',
          title: '250101',
          genre: 'Songs',
          ownerInstance: 'own',
        );
      service.status.value = const AiStatus(enabled: true);
      answers[base] = {'title': true, 'language': true};
    });

    test('offers suggestions only with active AI for own records', () async {
      service.status.value = null;
      await vm.loadSuggestions();
      service.status.value = const AiStatus(enabled: false);
      await vm.loadSuggestions();
      service.status.value = const AiStatus(enabled: true);
      vm.record.ownerInstance = 'other';
      await vm.loadSuggestions();
      expect(requests, isEmpty);
      expect(vm.suggestions.title, isFalse);

      vm.record.ownerInstance = 'own';
      await vm.loadSuggestions();
      expect(requests.single.$1, base);
      expect(requests.single.$2, {'genre': 'Songs'});
      expect(vm.suggestions.title, isTrue);
      expect(vm.suggestions.language, isTrue);
    });

    test('offers nothing on servers without suggestions', () async {
      answers.clear();
      await vm.loadSuggestions();

      expect(vm.suggestions.title, isFalse);
    });

    test('fills title and languages independently', () async {
      var title = Completer<dynamic>();
      answers['$base/title'] = title.future;
      answers['$base/language'] = {'success': true, 'value': 'Deutsch'};

      var pending = vm.suggestTitle();
      expect(vm.suggestingTitle, isTrue);
      expect(await vm.suggestTitle(), isFalse);
      expect(await vm.suggestLanguage(), isTrue);
      expect(vm.suggestingLanguage, isFalse);
      expect(vm.suggestingTitle, isTrue);
      expect(vm.record.language, 'Deutsch');

      title.complete({'success': true, 'value': 'Amazing Grace'});
      expect(await pending, isTrue);
      expect(vm.suggestingTitle, isFalse);
      expect(vm.record.title, 'Amazing Grace');
      expect(vm.title.text, 'Amazing Grace');
    });

    test('keeps a title typed meanwhile', () async {
      var title = Completer<dynamic>();
      answers['$base/title'] = title.future;
      var pending = vm.suggestTitle();
      vm.record.title = 'Typed';
      title.complete({'success': true, 'value': 'Amazing Grace'});

      expect(await pending, isFalse);
      expect(vm.record.title, 'Typed');
    });

    for (var (field, value) in [
      ('title', 'Amazing Grace'),
      ('language', 'Deutsch'),
    ]) {
      testWidgets('a suggested $field can be saved at once', (tester) async {
        tester.view.physicalSize = const Size(1000, 1200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        // Other tabs keep loading, so the form never settles.
        Future<void> settle() async {
          for (var i = 0; i < 5; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
        }

        var suggested = Completer<dynamic>();
        answers['$base/$field'] = suggested.future;
        await tester.pumpWidget(
          _app(
            RecordEditDialog(
              recordId: 'id',
              viewModel: _RecordViewModel(aiService: service),
            ),
          ),
        );
        await settle();
        bool canSave() =>
            tester
                .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
                .onPressed !=
            null;

        await tester.tap(
          find.byIcon(Symbols.auto_awesome).at(field == 'title' ? 0 : 1),
        );
        await settle();
        expect(canSave(), isFalse);

        // The answer arrives without any further input of the admin.
        suggested.complete({'success': true, 'value': value});
        await settle();
        expect(canSave(), isTrue);
      });
    }

    test('is cancelled with the dialog', () async {
      var title = Completer<dynamic>();
      answers['$base/title'] = title.future;
      var pending = vm.suggestTitle();
      vm.dispose();
      expect(token!.isCancelled, isTrue);
      title.complete({'success': true, 'value': 'Amazing Grace'});

      expect(await pending, isFalse);
    });
  });

  group('models', () {
    late SettingsAiViewModel vm;

    setUp(() {
      vm = SettingsAiViewModel(service: service)
        ..locales = lookupAppLocalizations(const Locale('en'))
        ..settings = AiSettings(chatEndpoint: 'http://llm:8000');
    });

    test('are loaded once and filtered by other texts', () async {
      answers['/media/ai/models/chat'] = {
        'success': true,
        'models': ['llama', 'qwen'],
      };

      expect(await vm.suggestModels('chat', ''), ['llama', 'qwen']);
      expect(await vm.suggestModels('chat', 'QW'), ['qwen']);
      expect(await vm.suggestModels('chat', 'qwen'), ['llama', 'qwen']);
      expect(requests, hasLength(1));

      vm.keys['chat']!.text = 'other';
      await vm.suggestModels('chat', '');
      expect(requests, hasLength(2));
      expect(await vm.suggestModels('embedding', ''), isEmpty);
      expect(requests, hasLength(2));
    });

    test('are loaded with the shared endpoint and key', () async {
      answers['/media/ai/models/embedding'] = {
        'success': true,
        'models': ['bge'],
      };
      vm.settings.sharedEndpoint = 'http://shared';

      expect(await vm.suggestModels('embedding', ''), ['bge']);
      vm.keys['embedding']!.text = 'unused';
      await vm.suggestModels('embedding', '');
      expect(requests, hasLength(1));

      vm.keys[SettingsAiViewModel.sharedApi]!.text = 'sk-shared';
      await vm.suggestModels('embedding', '');
      expect(requests, hasLength(2));

      vm.settings.embeddingEndpoint = 'http://own';
      await vm.suggestModels('embedding', '');
      expect(requests, hasLength(3));
    });

    test('show the error and allow any text', () async {
      answers['/media/ai/models/chat'] = {
        'success': false,
        'models': [],
        'message': '401 Unauthorized',
      };

      expect(await vm.suggestModels('chat', 'x'), isEmpty);
      expect(vm.modelErrors['chat'], '401 Unauthorized');
    });

    testWidgets('are shown when a field with a model gets the focus', (
      tester,
    ) async {
      var controller = TextEditingController(text: 'qwen');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          SuggestionField<String>(
            controller: controller,
            suggest: (_) => ['llama', 'qwen'],
            labelOf: (model) => model,
            isNamed: (model, text) => model == text,
            onSelected: (model) => controller.text = model,
            suggestOnFocus: true,
            builder: (context, focusNode) =>
                TextField(controller: controller, focusNode: focusNode),
          ),
        ),
      );

      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      await tester.tap(find.text('llama'));
      await tester.pumpAndSettle();

      expect(controller.text, 'llama');
      expect(find.text('qwen'), findsNothing);
    });
  });

  group('saving in the side pane', () {
    late SidePaneController pane;

    Future<void> pump(
      WidgetTester tester,
      Future<bool> Function(BuildContext context) edit,
    ) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      pane = SidePaneController()..wide = true;
      addTearDown(pane.dispose);
      await tester.pumpWidget(
        ChangeNotifierProvider<SidePaneController?>.value(
          value: pane,
          child: _app(
            Row(
              children: [
                Expanded(
                  child: Builder(
                    builder: (context) => TextButton(
                      onPressed: () => edit(context),
                      child: const Text('Edit'),
                    ),
                  ),
                ),
                SidePane(controller: pane),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
    }

    // The form notices changes by the clicks of the admin.
    Future<void> type(WidgetTester tester, Finder field, String text) async {
      await tester.tap(field);
      await tester.enterText(field, text);
      await tester.tap(field);
      await tester.pumpAndSettle();
    }

    Future<void> selectBeginning(WidgetTester tester) async {
      await tester.tap(find.byType(DropdownButtonFormField<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beginning of the text').last);
      await tester.pumpAndSettle();
    }

    late AiGenresViewModel vm;
    late AppLocalizations locales;

    setUp(() {
      locales = lookupAppLocalizations(const Locale('en'));
      vm = AiGenresViewModel(service: service);
      answers['/media/ai/templates'] = [];
      answers['/media/ai/genres'] = [
        {
          'genreId': 'g',
          'genreName': 'Rock',
          'transcribe': true,
          'titleMode': 0,
        },
      ];
    });

    testWidgets('a genre keeps the form open and refreshes the list quietly', (
      tester,
    ) async {
      var item = (await vm.load(locales)).single as AiGenreItem;
      await pump(tester, (context) => vm.edit(context, item.setting));
      await selectBeginning(tester);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.byType(AiGenreDialog), findsOneWidget);
      expect(pane.saves.value, 1);
      expect(pane.dirty.value, isFalse);
      expect(vm.refresh.value, 0);
    });

    testWidgets('a failed save keeps the changes of the form', (tester) async {
      var item = (await vm.load(locales)).single as AiGenreItem;
      await pump(tester, (context) => vm.edit(context, item.setting));
      await selectBeginning(tester);
      answers.remove('/media/ai/genres');

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Beginning of the text'), findsOneWidget);
      expect(pane.saves.value, 0);
      expect(pane.dirty.value, isTrue);
    });

    testWidgets('a genre keeps the switch changed in the list meanwhile', (
      tester,
    ) async {
      var item = (await vm.load(locales)).single as AiGenreItem;
      await pump(tester, (context) => vm.edit(context, item.setting));
      answers['/media/ai/genres'] = [
        {
          'genreId': 'g',
          'genreName': 'Rock',
          'transcribe': false,
          'titleMode': 0,
        },
      ];
      await vm.load(locales);
      await selectBeginning(tester);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(sent.last['transcribe'], isFalse);
      expect(sent.last['titleMode'], AiTitleMode.beginning);
    });

    testWidgets('a template stays open, a new one is closed', (tester) async {
      var templates = AiTemplatesViewModel(service: service);
      var template = AiPromptTemplate(templateId: 't', name: 'A', prompt: 'p');
      await pump(tester, (context) => templates.edit(context, template));
      await type(tester, find.byType(TextFormField).first, 'B');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.byType(PromptDialog), findsOneWidget);
      expect(pane.saves.value, 1);

      await tester.pumpWidget(const SizedBox());
      await pump(tester, templates.edit);
      await type(tester, find.byType(TextFormField).first, 'C');
      await type(tester, find.byType(TextFormField).last, 'prompt');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.byType(PromptDialog), findsNothing);
    });
  });

  group('transcript', () {
    const job = '/media/ai/jobs/id';
    const text = '/media/record/id/transcript';
    late TranscriptViewModel vm;
    late ValueNotifier<int> reloads;
    late int processed;

    Future<void> open(WidgetTester tester) async {
      reloads = ValueNotifier(0);
      processed = 0;
      vm = TranscriptViewModel(
        'id',
        service: service,
        onProcessed: () async => processed++,
        onReloaded: () => reloads.value++,
      );
      answers[text] = {'rawText': 'old', 'preparedText': 'old lines'};
      await tester.pumpWidget(
        _app(
          FormPane(
            title: 'Record',
            onSave: () {},
            reloads: reloads,
            child: TranscriptView(recordId: 'id', title: 'T', viewModel: vm),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await vm.watch();
      await tester.pumpAndSettle();
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      vm.dispose();
      reloads.dispose();
    }

    VoidCallback? button(WidgetTester tester) => tester
        .widget<IconButton>(
          find.ancestor(
            of: find.byIcon(Symbols.autorenew),
            matching: find.byType(IconButton),
          ),
        )
        .onPressed;

    bool canSave(WidgetTester tester) =>
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed !=
        null;

    testWidgets('is locked while processed and updated afterwards', (
      tester,
    ) async {
      answers[job] = {'processing': true};
      await open(tester);
      expect(button(tester), isNull);
      expect(find.byTooltip('The record is being processed'), findsOneWidget);

      await tester.tap(find.text('Original'));
      await tester.pumpAndSettle();
      answers[job] = {'processing': false};
      answers[text] = {'rawText': 'new', 'preparedText': 'new lines'};
      await tester.pump(TranscriptViewModel.watchInterval);
      await tester.pumpAndSettle();

      expect(button(tester), isNotNull);
      expect(find.text('new'), findsOneWidget);
      expect(processed, 1);
      await tester.tap(find.text('Prepared'));
      await tester.pumpAndSettle();
      expect(find.text('new lines'), findsOneWidget);
      expect(canSave(tester), isFalse);
      await close(tester);
    });

    testWidgets('keeps unsaved changes', (tester) async {
      answers[job] = {'processing': true};
      await open(tester);
      vm.prepared.text = 'typed';
      answers[job] = {'processing': false};
      answers[text] = {'rawText': 'new', 'preparedText': 'new lines'};
      await tester.pump(TranscriptViewModel.watchInterval);
      await tester.pumpAndSettle();

      expect(vm.prepared.text, 'typed');
      expect(find.textContaining('unsaved changes'), findsOneWidget);
      await close(tester);
    });

    testWidgets('is locked directly after starting the processing', (
      tester,
    ) async {
      answers[job] = {'processing': false};
      answers['/media/ai/reprocess'] = null;
      await open(tester);
      expect(button(tester), isNotNull);

      answers[job] = {'processing': true};
      await tester.tap(find.byIcon(Symbols.autorenew));
      await tester.pumpAndSettle();
      expect(button(tester), isNull);
      await close(tester);
    });

    testWidgets('stays usable on servers without the state', (tester) async {
      await open(tester);
      var count = requests.length;
      await tester.pump(TranscriptViewModel.watchInterval * 3);

      expect(button(tester), isNotNull);
      expect(requests, hasLength(count));
      await close(tester);
    });
  });

  group('settings that stay open', () {
    testWidgets('show saved keys as stored and removed ones as missing', (
      tester,
    ) async {
      answers['/media/ai/settings'] = null;
      answers['/media/ai/status'] = {'enabled': true};
      var vm = SettingsAiViewModel(service: service)
        ..locales = lookupAppLocalizations(const Locale('en'))
        ..settings = AiSettings(hasEmbeddingKey: true);
      late BuildContext form;
      await tester.pumpWidget(
        _app(
          Form(
            key: vm.formKey,
            child: Builder(
              builder: (context) {
                form = context;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      vm.keys['chat']!.text = 'sk-new';
      vm.removeKey('embedding');

      await vm.save(form);

      expect(sent.first['chatKey'], 'sk-new');
      expect(sent.first['embeddingKey'], '');
      expect(vm.hasKey('chat'), isTrue);
      expect(vm.hasKey('embedding'), isFalse);
      expect(vm.keyToSend('chat'), isNull);
      expect(vm.keyToSend('embedding'), isNull);
    });

    Future<void> openSettings(
      WidgetTester tester,
      Map<String, dynamic> settings,
    ) async {
      tester.view.physicalSize = const Size(1200, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      answers['/media/ai/settings'] = {
        ...settings,
        'vectorStoreAvailable': true,
      };
      answers['/media/ai/status'] = {'enabled': true};
      await tester.pumpWidget(_app(SettingsAiScreen(service: service)));
      await tester.pumpAndSettle();
    }

    Finder field(String key) => find.byKey(ValueKey(key), skipOffstage: false);

    testWidgets('show a new key, but offer nothing for a stored one', (
      tester,
    ) async {
      await openSettings(tester, {
        'sharedEndpoint': 'http://shared',
        'hasSharedKey': true,
      });
      var toggle = find.descendant(
        of: field('key-shared'),
        matching: find.byIcon(Symbols.visibility),
      );
      expect(field('key-shared'), findsOneWidget);
      expect(toggle, findsNothing);

      await tester.enterText(field('key-shared'), 'sk-new');
      await tester.pump();
      expect(toggle, findsOneWidget);
    });

    testWidgets('use the shared endpoint unless an own one is entered', (
      tester,
    ) async {
      await openSettings(tester, {
        'sharedEndpoint': '',
        'chatEndpoint': 'http://llm:8000',
      });
      expect(field('key-shared'), findsOneWidget);
      expect(field('key-chat'), findsOneWidget);
      for (var api in ['transcription', 'embedding', 'image']) {
        expect(field('endpoint-$api'), findsOneWidget);
        expect(field('key-$api'), findsNothing);
      }

      await tester.tap(field('endpoint-shared'));
      await tester.enterText(field('endpoint-shared'), 'http://shared');
      await tester.enterText(field('key-shared'), 'sk-shared');
      EditableText entered() => tester.widget(
        find.descendant(
          of: field('key-shared'),
          matching: find.byType(EditableText),
        ),
      );
      expect(entered().obscureText, isTrue);
      await tester.tap(
        find.descendant(
          of: field('key-shared'),
          matching: find.byIcon(Symbols.visibility),
        ),
      );
      await tester.pump();
      expect(entered().obscureText, isFalse);
      await tester.tap(find.text('Semantic search'));
      await tester.pumpAndSettle();
      await tester.enterText(field('endpoint-embedding'), 'http://own');
      await tester.pumpAndSettle();
      await tester.enterText(field('key-embedding'), 'sk-own');
      await tester.tap(field('key-embedding'));
      await tester.pumpAndSettle();
      sent.clear();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(sent.first['sharedEndpoint'], 'http://shared');
      expect(sent.first['sharedKey'], 'sk-shared');
      expect(sent.first['embeddingEndpoint'], 'http://own');
      expect(sent.first['embeddingKey'], 'sk-own');
      expect(sent.first['chatEndpoint'], 'http://llm:8000');
      expect(sent.first['transcriptionEndpoint'], '');
    });

    testWidgets('offer no shared endpoint for older servers', (tester) async {
      await openSettings(tester, {});

      expect(field('endpoint-shared'), findsNothing);
      expect(field('key-chat'), findsOneWidget);
    });

    test('new bitrates know their genre after saving', () {
      var vm = SettingsGenreBitrateViewModel()
        ..bitrates = [
          GenreBitrate(genreId: 'old', name: 'Renamed', bitrate: 96),
          GenreBitrate(name: 'New', bitrate: 128),
          GenreBitrate(),
        ];

      vm.assignGenreIds([
        GenreBitrate(genreId: 'n', name: 'New', bitrate: 128),
        GenreBitrate(genreId: 'r', name: 'Renamed', bitrate: 96),
      ]);

      expect(vm.bitrates.map((b) => b.genreId), ['r', 'n', null]);
    });
  });

  group('genre', () {
    Future<void> open(WidgetTester tester, int? titleMode) => tester.pumpWidget(
      _app(
        AiGenreDialog(
          setting: AiGenreSetting(genreName: 'Songs', titleMode: titleMode),
          templates: [
            AiPromptTemplate(
              templateId: 'song',
              name: 'Song',
              mode: AiPromptMode.format,
              builtIn: true,
            ),
          ],
          onSave: (_) async => true,
        ),
      ),
    );

    testWidgets('a built-in template selects the fitting title', (
      tester,
    ) async {
      await open(tester, AiTitleMode.content);
      expect(find.text('Content'), findsOneWidget);

      await tester.tap(find.byType(DropdownButtonFormField<String?>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Song').last);
      await tester.pumpAndSettle();

      expect(find.text('Beginning of the text'), findsOneWidget);
    });

    testWidgets('servers without title mode show no selection', (tester) async {
      await open(tester, null);

      expect(find.byType(DropdownButtonFormField<int>), findsNothing);
      expect(AiGenreSetting().toJson().containsKey('titleMode'), isFalse);
    });
  });
}
