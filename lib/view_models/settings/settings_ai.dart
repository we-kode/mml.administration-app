import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_settings.dart';
import 'package:mml_admin/services/ai/ai.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// View model of the dialog, that edits the settings of the AI processing.
class SettingsAiViewModel extends ChangeNotifier with DisposableNotifier {
  /// Smallest accepted context window.
  static const int minContextTokens = 2048;

  /// Largest accepted context window.
  static const int maxContextTokens = 2000000;

  final AiService _service;

  /// Key of the settings form.
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// Locales of the application.
  late AppLocalizations locales;

  /// The edited settings.
  AiSettings settings = AiSettings();

  /// The entered API keys by api. Empty entries keep the stored key.
  final Map<String, TextEditingController> keys = {
    for (var api in [sharedApi, ...apis]) api: TextEditingController(),
  };

  /// The entered model by api.
  final Map<String, TextEditingController> models = {
    for (var api in apis) api: TextEditingController(),
  };

  /// The errors of loading the models by api.
  final Map<String, String> modelErrors = {};

  final Map<String, ({String source, List<String> models})> _loadedModels = {};

  /// The apis whose stored key is removed on saving.
  final Set<String> removedKeys = {};

  /// The apis whose connection is tested at the moment.
  final Set<String> testing = {};

  /// The result of the last connection test by api.
  final Map<String, ({bool success, String message, int? statusCode})> results =
      {};

  /// Name of the api used for all models without an own endpoint.
  static const String sharedApi = 'shared';

  /// The apis of the AI processing.
  static const List<String> apis = [
    'transcription',
    'chat',
    'embedding',
    'image',
  ];

  /// Initializes the view model with the [service] to use.
  SettingsAiViewModel({AiService? service})
    : _service = service ?? AiService.getInstance();

  /// Loads the settings.
  Future<bool> init(BuildContext context) async {
    locales = AppLocalizations.of(context)!;
    try {
      settings = await _service.settings();
      models['transcription']!.text = settings.transcriptionModel;
      models['chat']!.text = settings.chatModel;
      models['embedding']!.text = settings.embeddingModel;
      models['image']!.text = settings.imageModel;
      return true;
    } catch (_) {
      // Errors are shown by the api service.
      return false;
    }
  }

  /// Whether the server supports a shared api.
  bool get supportsShared => settings.sharedEndpoint != null;

  /// Whether the [api] has no own endpoint, so the shared one is used.
  bool usesShared(String api) => supportsShared && _endpoint(api).isEmpty;

  String _endpoint(String api) => switch (api) {
    sharedApi => settings.sharedEndpoint ?? '',
    'transcription' => settings.transcriptionEndpoint,
    'chat' => settings.chatEndpoint,
    'image' => settings.imageEndpoint,
    _ => settings.embeddingEndpoint,
  };

  @override
  void dispose() {
    for (var controller in [...keys.values, ...models.values]) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Returns the models of the [api] containing the [text] or all, if the text
  /// already is the name of one. They are loaded once for each entered
  /// endpoint and key; without them any model can be entered.
  Future<List<String>> suggestModels(String api, String text) async {
    formKey.currentState?.save();
    _applyKeys();
    var used = usesShared(api) ? sharedApi : api;
    var endpoint = _endpoint(used);
    if (endpoint.isEmpty || validateEndpoint(endpoint) != null) {
      return [];
    }

    var source = '$endpoint ${keyToSend(used)}';
    if (_loadedModels[api]?.source != source) {
      var error = '';
      try {
        var loaded = await _service.models(api, settings);
        error = loaded.error ?? '';
        if (loaded.error == null) {
          _loadedModels[api] = (source: source, models: loaded.models);
        }
      } catch (_) {
        // Servers without the list of models or invalid other settings.
      }
      if (disposed) {
        return [];
      }
      if (error != (modelErrors[api] ?? '')) {
        modelErrors[api] = error;
        notifyListeners();
      }
      if (_loadedModels[api]?.source != source) {
        return [];
      }
    }

    var all = _loadedModels[api]!.models;
    var searched = text.toLowerCase();
    return all.contains(text)
        ? all
        : all.where((model) => model.toLowerCase().contains(searched)).toList();
  }

  /// Returns whether an API key of the [api] is stored and not removed.
  bool hasKey(String api) =>
      !removedKeys.contains(api) &&
      switch (api) {
        sharedApi => settings.hasSharedKey,
        'transcription' => settings.hasTranscriptionKey,
        'chat' => settings.hasChatKey,
        'image' => settings.hasImageKey,
        _ => settings.hasEmbeddingKey,
      };

  /// Removes the stored API key of the [api] on saving.
  void removeKey(String api) {
    removedKeys.add(api);
    keys[api]!.clear();
    notifyListeners();
  }

  /// Notifies the view after a setting changed, which changes the form.
  void changed() => notifyListeners();

  /// Returns an error if the [value] is no http or https URL.
  String? validateEndpoint(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    var uri = Uri.tryParse(value.trim());
    var host = uri?.host.toLowerCase() ?? '';
    var internal =
        host == 'localhost' ||
        host.startsWith('127.') ||
        host == '::1' ||
        host == '0.0.0.0' ||
        host.startsWith('wekode.mml.');
    return uri != null &&
            (uri.scheme == 'http' || uri.scheme == 'https') &&
            host.isNotEmpty &&
            !internal &&
            uri.userInfo.isEmpty &&
            !uri.hasQuery &&
            !uri.hasFragment
        ? null
        : locales.aiInvalidUrl;
  }

  /// Returns an error if the [value] is no language code.
  String? validateLanguage(String? value) {
    return value == null ||
            value.isEmpty ||
            RegExp(r'^[a-z]{2,3}$').hasMatch(value)
        ? null
        : locales.aiInvalidLanguage;
  }

  /// Returns an error if the [value] is no valid context window.
  String? validateContext(String? value) {
    var tokens = int.tryParse(value ?? '');
    return tokens != null &&
            tokens >= minContextTokens &&
            tokens <= maxContextTokens
        ? null
        : locales.aiInvalidContext;
  }

  /// Returns an error if the [value] is no valid similarity.
  String? validateThreshold(String? value) {
    var threshold = double.tryParse((value ?? '').replaceAll(',', '.'));
    return threshold != null && threshold >= 0.05 && threshold <= 0.95
        ? null
        : locales.aiInvalidThreshold;
  }

  /// Returns the key of the [api] to send: null keeps the stored key, an
  /// empty text removes it.
  String? keyToSend(String api) {
    var entered = keys[api]!.text.trim();
    if (entered.isNotEmpty) {
      return entered;
    }

    return removedKeys.contains(api) ? '' : null;
  }

  void _applyKeys() => settings
    ..sharedKey = keyToSend(sharedApi)
    ..transcriptionKey = keyToSend('transcription')
    ..chatKey = keyToSend('chat')
    ..embeddingKey = keyToSend('embedding')
    ..imageKey = keyToSend('image');

  /// Validates and saves the settings and closes the dialog.
  Future<void> save(BuildContext context) async {
    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    formKey.currentState!.save();
    _applyKeys();
    var nav = Navigator.of(context);
    try {
      await _service.saveSettings(settings);
      _keysSaved();
      nav.pop(true);
    } catch (_) {
      // Errors are shown by the api service.
    }
  }

  /// Shows the entered keys as stored and the removed ones as missing, because
  /// the form stays open after saving.
  void _keysSaved() {
    settings
      ..hasSharedKey = _isKeyStored(sharedApi)
      ..hasTranscriptionKey = _isKeyStored('transcription')
      ..hasChatKey = _isKeyStored('chat')
      ..hasEmbeddingKey = _isKeyStored('embedding')
      ..hasImageKey = _isKeyStored('image');
    removedKeys.clear();
    for (var controller in keys.values) {
      controller.clear();
    }
    notifyListeners();
  }

  bool _isKeyStored(String api) =>
      keys[api]!.text.trim().isNotEmpty || hasKey(api);

  /// Tests the entered settings of the [api] without saving them. The result
  /// is shown in the dialog.
  Future<void> test(String api) async {
    var form = formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    form.save();
    _applyKeys();
    testing.add(api);
    results.remove(api);
    notifyListeners();
    try {
      results[api] = await _service.test(api, settings);
    } catch (_) {
      // Errors are shown by the api service.
    } finally {
      testing.remove(api);
      notifyListeners();
    }
  }
}
