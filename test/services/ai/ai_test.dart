import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/types/ai/ai_job_state.dart';
import 'package:mml_admin/models/ai/ai_genre_setting.dart';
import 'package:mml_admin/models/ai/ai_settings.dart';
import 'package:mml_admin/models/ai/transcript.dart';
import 'package:mml_admin/models/records/record.dart';
import 'package:mml_admin/services/ai/ai.dart';
import 'package:mml_admin/services/ai/ai_suggestion_exception.dart';
import 'package:mml_admin/types/ai/ai_reasoning_mode.dart';

void main() {
  late List<(String, String?, Map<String, dynamic>?, dynamic)> requests;
  late dynamic answer;
  late AiService service;

  DioException notFound() {
    var options = RequestOptions();
    return DioException(
      requestOptions: options,
      response: Response(requestOptions: options, statusCode: 404),
    );
  }

  setUp(() {
    requests = [];
    answer = null;
    service = AiService.test((
      path, {
      data,
      queryParameters,
      cancelToken,
      options,
    }) async {
      requests.add((path, options?.method, queryParameters, data));
      if (answer is DioException) throw answer as DioException;
      return Response(
        requestOptions: RequestOptions(path: path),
        data: answer,
      );
    });
  });

  test('a server without AI processing has no status', () async {
    answer = notFound();

    await service.refresh();

    expect(service.status.value, isNull);
  });

  test('loads the status', () async {
    answer = {'enabled': true, 'semanticSearch': false};

    await service.refresh();

    expect(service.status.value!.enabled, isTrue);
    expect(service.status.value!.vectorStoreAvailable, isFalse);
  });

  test('switching the AI off keeps all other settings and keys', () async {
    answer = {
      'enabled': true,
      'titleGeneration': true,
      'chatEndpoint': 'http://llm',
      'chatModel': 'qwen',
      'hasChatKey': true,
    };

    await service.setEnabled(false);

    expect(requests.map((r) => (r.$1, r.$2)), [
      ('/media/ai/settings', 'GET'),
      ('/media/ai/settings', 'POST'),
      ('/media/ai/status', 'GET'),
    ]);
    var sent = requests[1].$4;
    expect(sent['enabled'], isFalse);
    expect(sent['titleGeneration'], isTrue);
    expect(sent['chatEndpoint'], 'http://llm');
    expect(sent['chatModel'], 'qwen');
    expect(sent.containsKey('chatKey'), isFalse);
  });

  test('settings never send the stored-key flags and keep unset keys', () {
    var settings = AiSettings.fromJson({
      'enabled': true,
      'chatEndpoint': 'http://llm',
      'hasChatKey': true,
      'reasoningMode': AiReasoningMode.effort,
      'reasoningEffort': 'low',
      'reasoningEfforts': ['none', 'low'],
    })..embeddingKey = '';

    var json = settings.toJson();

    expect(settings.hasChatKey, isTrue);
    expect(json.containsKey('hasChatKey'), isFalse);
    expect(json.containsKey('reasoningEfforts'), isFalse);
    expect(json.containsKey('chatKey'), isFalse);
    expect(json['embeddingKey'], '');
    expect(json['reasoningEffort'], 'low');
  });

  test('returns the image of a created cover or the error', () async {
    answer = {'success': true, 'image': 'AQID'};
    expect(await service.designCover('Summer'), [1, 2, 3]);

    answer = {'success': false, 'message': 'Timeout'};
    expect(
      () => service.designCover('Summer'),
      throwsA(isA<AiSuggestionException>()),
    );
  });

  test('saves the settings and reloads the status', () async {
    answer = {'enabled': true};

    await service.saveSettings(AiSettings(enabled: true));

    expect(requests.first.$1, '/media/ai/settings');
    expect(requests.first.$2, 'POST');
    expect(requests.last.$1, '/media/ai/status');
  });

  test('tests the entered settings and reports the error', () async {
    answer = {
      'success': false,
      'message': '429 Too Many Requests',
      'statusCode': 429,
    };
    var settings = AiSettings(chatModel: 'unsaved')..chatKey = 'sk-new';

    var result = await service.test('chat', settings);

    expect(result.success, isFalse);
    expect(result.message, '429 Too Many Requests');
    expect(result.statusCode, 429);
    expect(requests.single.$1, '/media/ai/test/chat');
    var sent = requests.single.$4 as Map<String, dynamic>;
    expect(sent['chatModel'], 'unsaved');
    expect(sent['chatKey'], 'sk-new');
  });

  test('a record without transcript has none', () async {
    answer = notFound();

    expect(await service.transcript('id'), isNull);
  });

  test('saves an edited transcript', () async {
    await service.saveTranscript(
      'id',
      Transcript(rawText: 'raw', preparedText: 'prepared'),
    );

    expect(requests.single.$1, '/media/record/id/transcript');
    expect(requests.single.$2, 'PUT');
    expect(requests.single.$4, {'rawText': 'raw', 'preparedText': 'prepared'});
  });

  test('loads the jobs with their total count', () async {
    answer = {
      'totalCount': 3,
      'items': [
        {'recordId': 'a', 'title': 'Song', 'step': 1, 'failed': true},
      ],
    };

    var (jobs, count) = await service.jobs(states: {AiJobState.failed});

    expect(count, 3);
    expect(jobs.single.failed, isTrue);
    expect(requests.single.$2, 'POST');
    expect(requests.single.$4['failedOnly'], isTrue);
    expect(requests.single.$4['states'], [AiJobState.failed]);
    expect(requests.single.$4.containsKey('steps'), isFalse);
  });

  test('reprocesses records', () async {
    await service.reprocess(['a'], force: true);

    expect(requests.single.$4, {
      'recordIds': ['a'],
      'force': true,
    });
  });

  test('genre settings prepare only with a template or custom prompt', () {
    expect(AiGenreSetting(transcribe: true).prepares, isFalse);
    expect(AiGenreSetting(templateId: 't').prepares, isTrue);
    expect(AiGenreSetting(customPrompt: '  ').prepares, isFalse);
    expect(
      AiGenreSetting.fromJson({'genreId': null, 'genreName': 'x'}).toJson(),
      isNot(contains('genreName')),
    );
  });

  test('records of servers without AI processing have no transcript', () {
    expect(Record.fromJson({'recordId': 'a'}).hasTranscript, isFalse);
    expect(
      Record.fromJson({'recordId': 'a', 'hasTranscript': true}).hasTranscript,
      isTrue,
    );
  });
}
