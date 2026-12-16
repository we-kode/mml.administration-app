import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/progress_indicator.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_settings.dart';
import 'package:mml_admin/services/ai.dart';
import 'package:mml_admin/services/router.dart';

/// View model of the dialog, that edits the settings of the AI processing.
class SettingsAiViewModel extends ChangeNotifier {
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
    for (var api in apis) api: TextEditingController(),
  };

  /// The apis whose stored key is removed on saving.
  final Set<String> removedKeys = {};

  /// The apis whose connection is tested at the moment.
  final Set<String> testing = {};

  /// The result of the last connection test by api.
  final Map<String, ({bool success, String message, int? statusCode})> results =
      {};

  /// The apis of the AI processing.
  static const List<String> apis = ['transcription', 'chat', 'embedding'];

  /// Initializes the view model with the [service] to use.
  SettingsAiViewModel({AiService? service})
    : _service = service ?? AiService.getInstance();

  /// Loads the settings.
  Future<bool> init(BuildContext context) async {
    locales = AppLocalizations.of(context)!;
    try {
      settings = await _service.settings();
      return true;
    } catch (_) {
      // Errors are shown by the api service.
      return false;
    }
  }

  @override
  void dispose() {
    for (var controller in keys.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Returns whether an API key of the [api] is stored and not removed.
  bool hasKey(String api) =>
      !removedKeys.contains(api) &&
      switch (api) {
        'transcription' => settings.hasTranscriptionKey,
        'chat' => settings.hasChatKey,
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

  /// Validates and saves the settings and closes the dialog.
  Future<void> save(BuildContext context) async {
    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    formKey.currentState!.save();
    settings
      ..transcriptionKey = keyToSend('transcription')
      ..chatKey = keyToSend('chat')
      ..embeddingKey = keyToSend('embedding');
    var nav = Navigator.of(context);
    showProgressIndicator();
    try {
      await _service.saveSettings(settings);
      nav.pop();
    } catch (_) {
      // Errors are shown by the api service.
    } finally {
      RouterService.getInstance().navigatorKey.currentState!.pop();
    }
  }

  /// Tests the entered settings of the [api] without saving them. The result
  /// is shown in the dialog.
  Future<void> test(String api) async {
    var form = formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    form.save();
    settings
      ..transcriptionKey = keyToSend('transcription')
      ..chatKey = keyToSend('chat')
      ..embeddingKey = keyToSend('embedding');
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
