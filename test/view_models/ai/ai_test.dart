import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/types/ai/ai_job_state.dart';
import 'package:mml_admin/types/ai/ai_job_step.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/l10n/admin_app_localizations_en.dart';
import 'package:mml_admin/models/ai/ai_genre_setting.dart';
import 'package:mml_admin/models/ai/ai_settings.dart';
import 'package:mml_admin/services/ai/ai.dart';
import 'package:mml_admin/view_models/ai/genre_item.dart';
import 'package:mml_admin/view_models/ai/genres.dart';
import 'package:mml_admin/view_models/ai/job_item.dart';
import 'package:mml_admin/view_models/ai/jobs.dart';
import 'package:mml_admin/view_models/ai/template_item.dart';
import 'package:mml_admin/view_models/ai/templates.dart';
import 'package:mml_admin/view_models/settings/settings_ai.dart';

void main() {
  late List<(String, dynamic)> requests;
  late Map<String, dynamic> answers;

  AiService service() => AiService.test((
    path, {
    data,
    queryParameters,
    cancelToken,
    options,
  }) async {
    requests.add((path, data));
    return Response(
      requestOptions: RequestOptions(path: path),
      data: answers[path],
    );
  });

  setUp(() {
    PermissionService.getInstance().permissions.value = AdminPermissions.all;
    requests = [];
    answers = {};
  });

  group('settings', () {
    late SettingsAiViewModel vm;

    setUp(() {
      vm = SettingsAiViewModel(service: service())
        ..locales = AppLocalizationsEn()
        ..settings = AiSettings(hasChatKey: true);
    });

    test('an empty key keeps the stored key', () {
      expect(vm.keyToSend('chat'), isNull);
      expect(vm.hasKey('chat'), isTrue);
    });

    test('an entered key replaces the stored key', () {
      vm.keys['chat']!.text = ' sk-new ';

      expect(vm.keyToSend('chat'), 'sk-new');
    });

    test('a removed key is sent empty', () {
      vm.removeKey('chat');

      expect(vm.keyToSend('chat'), '');
      expect(vm.hasKey('chat'), isFalse);
    });

    test('validates endpoints, languages and numbers', () {
      expect(vm.validateEndpoint('http://192.168.1.5:8000/v1'), isNull);
      expect(vm.validateEndpoint(''), isNull);
      expect(vm.validateEndpoint('ftp://llm'), isNotNull);
      expect(vm.validateEndpoint('https://user:pw@llm'), isNotNull);
      expect(vm.validateEndpoint('http://localhost:1234'), isNotNull);
      expect(vm.validateEndpoint('http://wekode.mml.db:5432'), isNotNull);
      expect(vm.validateLanguage('de'), isNull);
      expect(vm.validateLanguage('German'), isNotNull);
      expect(vm.validateContext('1024'), isNotNull);
      expect(vm.validateContext('32768'), isNull);
      expect(vm.validateThreshold('0,7'), isNull);
      expect(vm.validateThreshold('1'), isNotNull);
    });
  });

  group('genres', () {
    late AiGenresViewModel vm;

    setUp(() {
      answers['/media/ai/templates'] = [
        {'templateId': 'song', 'name': 'Song', 'prompt': 'p', 'mode': 0},
      ];
      answers['/media/ai/genres'] = [
        {'genreId': null, 'genreName': null, 'transcribe': true},
        {'genreId': 'g', 'genreName': 'Rock', 'templateId': 'song'},
      ];
      vm = AiGenresViewModel(service: service());
    });

    test('names the records without genre and filters by name', () async {
      var all = await vm.load(AppLocalizationsEn());
      var rock = await vm.load(AppLocalizationsEn(), filter: 'ro');

      expect(
        all.whereType<AiGenreItem>().map((i) => i.getDisplayDescription()),
        ['Without genre', 'Rock'],
      );
      expect(rock.totalCount, 1);
      expect((rock.single as AiGenreItem).template?.name, 'Song');
    });

    test('saves a switched transcription at once and reloads', () async {
      var setting = AiGenreSetting(genreId: 'g');

      await vm.setTranscribe(setting, true);

      expect(requests.last.$1, '/media/ai/genres');
      expect(requests.last.$2['transcribe'], isTrue);
      expect(vm.refresh.value, 1);
    });
  });

  group('templates', () {
    test('filters by name and prompt and keeps built-in templates', () async {
      answers['/media/ai/templates'] = [
        {
          'templateId': 'a',
          'name': 'Song',
          'prompt': 'verses',
          'builtIn': true,
        },
        {'templateId': 'b', 'name': 'Sermon', 'prompt': 'quotes', 'mode': 1},
      ];
      var vm = AiTemplatesViewModel(service: service());

      var items = (await vm.load(filter: 'QUOTES')).whereType<AiTemplateItem>();
      var all = (await vm.load()).whereType<AiTemplateItem>().toList();

      expect(items.single.template.templateId, 'b');
      expect(all.first.isDeletable, isFalse);
      expect(all.last.isDeletable, isTrue);
    });
  });

  group('jobs', () {
    late AiJobsViewModel vm;

    setUp(() {
      answers['/media/ai/jobs'] = {
        'items': [
          {'recordId': 'r1', 'title': 'Sermon', 'failed': true},
          {'recordId': 'r2', 'title': 'Song'},
        ],
        'totalCount': 2,
      };
      vm = AiJobsViewModel(service: service());
    });

    tearDown(() => vm.dispose());

    test('loads the filtered page of jobs', () async {
      vm.filter
        ..setStates([AiJobState.running, AiJobState.retrying])
        ..setSteps([AiJobStep.title]);
      answers['/media/ai/jobs']['totalCount'] = 102;

      var jobs = await vm.load(filter: 'ser', offset: 100, take: 150);

      expect(jobs.totalCount, 102);
      expect((jobs[100] as AiJobItem).job.recordId, 'r1');
      expect(requests.last.$2, {
        'failedOnly': false,
        'states': [AiJobState.running, AiJobState.retrying],
        'steps': [AiJobStep.title],
        'filter': 'ser',
        'skip': 100,
        'take': 100,
      });
    });

    test('excluded states and steps load the other ones, all excluded '
        'load nothing', () async {
      vm.filter
        ..setStates([AiJobState.failed], exclude: true)
        ..setSteps([AiJobStep.transcribe, AiJobStep.embed], exclude: true);

      await vm.load();

      expect(requests.last.$2['states'], [
        AiJobState.waiting,
        AiJobState.running,
        AiJobState.retrying,
      ]);
      expect(requests.last.$2['steps'], [AiJobStep.prepare, AiJobStep.title]);

      var sent = requests.length;
      vm.filter.setStates(AiJobState.all, exclude: true);
      var jobs = await vm.load();
      expect(jobs.totalCount, 0);
      expect(requests.length, sent);
    });

    test('retries and cancels from the item and reloads', () async {
      var jobs = (await vm.load()).whereType<AiJobItem>().toList();

      jobs.first.onRetry!();
      await pumpEventQueue();
      jobs.last.onCancel!();
      await pumpEventQueue();

      expect(requests[requests.length - 2].$1, '/media/ai/jobs/r1/retry');
      expect(requests.last.$1, '/media/ai/jobs/r2');
      expect(vm.refresh.value, 2);
    });
  });
}
