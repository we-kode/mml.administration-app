import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/ai/ai_genre_setting.dart';
import 'package:mml_admin/models/ai/ai_job.dart';
import 'package:mml_admin/models/ai/ai_prompt_template.dart';
import 'package:mml_admin/models/ai/ai_settings.dart';
import 'package:mml_admin/models/ai/ai_status.dart';
import 'package:mml_admin/models/ai/ai_suggestions.dart';
import 'package:mml_admin/models/ai/transcript.dart';
import 'package:mml_admin/models/records/record.dart';
import 'package:mml_admin/services/ai/ai_suggestion_exception.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/types/ai/ai_job_state.dart';
import 'package:mml_admin/extensions/common/dio_exception.dart';

/// Service that changes the AI processing of the server: settings, prompts,
/// jobs and transcripts.
class AiService {
  /// Number of jobs loaded at once.
  static const int jobPageSize = 100;

  static const Map<String, dynamic> _silent = {ApiService.silentKey: true};

  static final AiService _instance = AiService._(
    ApiService.getInstance().request,
  );

  final Future<Response<dynamic>> Function(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
  })
  _request;

  /// Last loaded state of the AI features, null as long as it is not loaded
  /// or if the server does not support them.
  final ValueNotifier<AiStatus?> status = ValueNotifier(null);

  AiService._(this._request);

  /// Creates a service, which sends its requests with [request].
  @visibleForTesting
  AiService.test(this._request);

  /// Returns the singleton instance of the [AiService].
  static AiService getInstance() {
    return _instance;
  }

  /// Loads the state of the AI features. Servers without AI features answer
  /// with 404, then the state is null.
  Future<void> refresh() async {
    try {
      var response = await _request(
        '/media/ai/status',
        options: Options(method: 'GET'),
      );
      status.value = AiStatus.fromJson(response.data);
    } on DioException catch (e) {
      if (e.isNotFound) {
        status.value = null;
      }
    } catch (_) {
      // Other errors are shown by the api service, the last state is kept.
    }
  }

  /// Loads the settings without API keys.
  Future<AiSettings> settings() async {
    var response = await _request(
      '/media/ai/settings',
      options: Options(method: 'GET'),
    );
    return AiSettings.fromJson(response.data);
  }

  /// Saves the [settings] and reloads the state.
  Future<void> saveSettings(AiSettings settings) async {
    await _request(
      '/media/ai/settings',
      data: settings.toJson(),
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
    );
    await refresh();
  }

  /// Switches the AI features on or off and keeps all other settings.
  Future<void> setEnabled(bool enabled) async => saveSettings(
    await settings()
      ..enabled = enabled,
  );

  /// Tests the [settings] of the [api] (transcription, chat or embedding)
  /// without saving them. Returns whether the API answered, otherwise the
  /// error and the status code of the answer, e.g. 429 if the provider limits
  /// the requests.
  Future<({bool success, String message, int? statusCode})> test(
    String api,
    AiSettings settings,
  ) async {
    var response = await _request(
      '/media/ai/test/$api',
      data: settings.toJson(),
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
    );
    return (
      success: response.data['success'] == true,
      message: response.data['message'] as String? ?? '',
      statusCode: response.data['statusCode'] as int?,
    );
  }

  /// Loads the names of the models the [api] (transcription, chat or
  /// embedding) offers with the [settings], which are not saved, or the error.
  Future<({List<String> models, String? error})> models(
    String api,
    AiSettings settings,
  ) async {
    var response = await _request(
      '/media/ai/models/$api',
      data: settings.toJson(),
      options: Options(
        method: 'POST',
        contentType: Headers.jsonContentType,
        extra: _silent,
      ),
    );
    return (
      models: [for (var model in response.data['models']) model as String],
      error: response.data['success'] == true
          ? null
          : response.data['message'] as String? ?? '',
    );
  }

  /// Loads which values the AI can suggest for the record with the [recordId]
  /// and the [genre]. Servers without suggestions offer none.
  Future<AiSuggestions> suggestions(String recordId, String? genre) async {
    try {
      var response = await _request(
        '/media/ai/suggestions/$recordId',
        queryParameters: {'genre': genre},
        options: Options(method: 'GET', extra: _silent),
      );
      return AiSuggestions.fromJson(response.data);
    } on DioException {
      return const AiSuggestions();
    }
  }

  /// Returns a title for the record with the [recordId] and the [genre] or
  /// null if its content is not recognisable.
  Future<String?> suggestTitle(
    String recordId,
    String? genre, {
    CancelToken? cancelToken,
  }) => _suggest('$recordId/title', {'genre': genre}, cancelToken);

  /// Returns the languages of the record with the [recordId] as stored in
  /// records or null if they are not recognisable.
  Future<String?> suggestLanguage(
    String recordId, {
    CancelToken? cancelToken,
  }) => _suggest('$recordId/language', null, cancelToken);

  Future<String?> _suggest(
    String path,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  ) async {
    var response = await _request(
      '/media/ai/suggestions/$path',
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      options: Options(method: 'POST', extra: _silent),
    );
    if (response.data['success'] != true) {
      throw AiSuggestionException(response.data['message'] as String? ?? '');
    }

    return response.data['value'] as String?;
  }

  /// Returns the image of a cover for the [description].
  Future<Uint8List> designCover(
    String description, {
    CancelToken? cancelToken,
  }) async {
    var response = await _request(
      '/media/ai/cover',
      data: {'description': description},
      cancelToken: cancelToken,
      options: Options(
        method: 'POST',
        contentType: Headers.jsonContentType,
        extra: _silent,
      ),
    );
    if (response.data['success'] != true) {
      throw AiSuggestionException(response.data['message'] as String? ?? '');
    }

    return base64Decode(response.data['image']);
  }

  /// Loads the built-in and the admin defined prompt templates.
  Future<List<AiPromptTemplate>> templates() async {
    var response = await _request(
      '/media/ai/templates',
      options: Options(method: 'GET'),
    );
    return [for (var item in response.data) AiPromptTemplate.fromJson(item)];
  }

  /// Creates or changes the [template].
  Future<void> saveTemplate(AiPromptTemplate template) async {
    await _request(
      '/media/ai/templates',
      data: template.toJson(),
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
    );
  }

  /// Removes the template with the [templateId].
  Future<void> deleteTemplate(String templateId) async {
    await _request(
      '/media/ai/templates/$templateId',
      options: Options(method: 'DELETE'),
    );
  }

  /// Loads the settings of all genres. The first entry is the setting of the
  /// records without genre.
  Future<List<AiGenreSetting>> genres() async {
    var response = await _request(
      '/media/ai/genres',
      options: Options(method: 'GET'),
    );
    return [for (var item in response.data) AiGenreSetting.fromJson(item)];
  }

  /// Saves the [setting] of one genre.
  Future<void> saveGenre(AiGenreSetting setting) async {
    await _request(
      '/media/ai/genres',
      data: setting.toJson(),
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
    );
  }

  /// Loads [take] pending, running or failed jobs, oldest first, starting at
  /// [offset] and their total count. Only jobs in the [states] and [steps]
  /// are loaded, if they are not empty, and only jobs of records whose title
  /// contains the [filter].
  Future<(List<AiJob>, int)> jobs({
    Set<int> states = const {},
    Set<int> steps = const {},
    String? filter,
    int offset = 0,
    int take = jobPageSize,
  }) async {
    var response = await _request(
      '/media/ai/jobs',
      data: {
        // Servers without the states filter only know this flag.
        'failedOnly': states.length == 1 && states.contains(AiJobState.failed),
        if (states.isNotEmpty) 'states': states.toList(),
        if (steps.isNotEmpty) 'steps': steps.toList(),
        if (filter?.trim().isNotEmpty ?? false) 'filter': filter!.trim(),
        'skip': offset,
        'take': take.clamp(1, jobPageSize),
      },
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
    );
    return (
      [for (var item in response.data['items']) AiJob.fromJson(item)],
      response.data['totalCount'] as int,
    );
  }

  /// Returns whether the record with the [recordId] is processed or waits for
  /// its processing, or null if the server does not tell it.
  Future<bool?> isProcessing(String recordId) async {
    try {
      var response = await _request(
        '/media/ai/jobs/$recordId',
        options: Options(method: 'GET', extra: _silent),
      );
      return response.data['processing'] == true;
    } on DioException catch (e) {
      // Older servers know the path only to delete jobs, revoked permissions
      // do not come back while the form is open.
      var status = e.response?.statusCode ?? 0;
      if (status >= 400 && status < 500) {
        return null;
      }
      rethrow;
    }
  }

  /// Makes the failed job of the record with the [recordId] due again.
  Future<void> retry(String recordId) async {
    await _request(
      '/media/ai/jobs/$recordId/retry',
      options: Options(method: 'POST'),
    );
  }

  /// Cancels the job of the record with the [recordId]. A running job is
  /// stopped.
  Future<void> cancel(String recordId) async {
    await _request(
      '/media/ai/jobs/$recordId',
      options: Options(method: 'DELETE'),
    );
  }

  /// Creates jobs for all records of transcribed genres without transcript.
  /// Returns the number of created jobs.
  Future<int> backfill() async {
    var response = await _request(
      '/media/ai/backfill',
      options: Options(method: 'POST'),
    );
    return response.data as int;
  }

  /// Processes the records with the [recordIds] again. Transcripts changed by
  /// an admin are only replaced if [force] is set.
  Future<void> reprocess(List<String> recordIds, {bool force = false}) async {
    await _request(
      '/media/ai/reprocess',
      data: {'recordIds': recordIds, 'force': force},
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
    );
  }

  /// Loads the records similar to the record with the [recordId]: versions
  /// with the same title first, then records with similar transcripts.
  Future<List<Record>> similar(String recordId) async {
    var response = await _request(
      '/media/record/$recordId/similar',
      options: Options(method: 'GET'),
    );
    return [for (var item in response.data['items']) Record.fromJson(item)];
  }

  /// Loads the transcript of the record with the [recordId] or null if the
  /// record has none.
  Future<Transcript?> transcript(String recordId) async {
    try {
      var response = await _request(
        '/media/record/$recordId/transcript',
        options: Options(method: 'GET'),
      );
      return Transcript.fromJson(response.data);
    } on DioException catch (e) {
      if (e.isNotFound) {
        return null;
      }
      rethrow;
    }
  }

  /// Saves the [transcript] of the record with the [recordId].
  Future<void> saveTranscript(String recordId, Transcript transcript) async {
    await _request(
      '/media/record/$recordId/transcript',
      data: transcript.toJson(),
      options: Options(method: 'PUT', contentType: Headers.jsonContentType),
    );
  }
}
