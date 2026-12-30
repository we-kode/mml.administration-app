import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/ai/ai_settings.dart';

/// Entered API keys of the AI settings. The server never returns a stored key,
/// only whether there is one.
class AiApiKeys {
  /// Fields of the keys by api. Empty entries keep the stored key.
  final Map<String, TextEditingController> fields;

  final Set<String> _removed = {};

  /// Initializes the keys of the [apis].
  AiApiKeys(Iterable<String> apis)
    : fields = {for (var api in apis) api: TextEditingController()};

  /// Returns whether a key of the [api] is stored in the [settings] and not
  /// removed.
  bool isStored(AiSettings settings, String api) =>
      !_removed.contains(api) &&
      switch (api) {
        'shared' => settings.hasSharedKey,
        'transcription' => settings.hasTranscriptionKey,
        'chat' => settings.hasChatKey,
        'image' => settings.hasImageKey,
        _ => settings.hasEmbeddingKey,
      };

  /// Removes the stored key of the [api] on saving.
  void remove(String api) {
    _removed.add(api);
    fields[api]!.clear();
  }

  /// Returns the key of the [api] to send: null keeps the stored key, an empty
  /// text removes it.
  String? toSend(String api) {
    var entered = fields[api]!.text.trim();
    if (entered.isNotEmpty) {
      return entered;
    }

    return _removed.contains(api) ? '' : null;
  }

  /// Applies the entered keys to the [settings].
  void applyTo(AiSettings settings) => settings
    ..sharedKey = toSend('shared')
    ..transcriptionKey = toSend('transcription')
    ..chatKey = toSend('chat')
    ..embeddingKey = toSend('embedding')
    ..imageKey = toSend('image');

  /// Marks the entered keys as stored in the saved [settings] and the removed
  /// ones as missing.
  void onSaved(AiSettings settings) {
    bool stored(String api) =>
        fields[api]!.text.trim().isNotEmpty || isStored(settings, api);
    settings
      ..hasSharedKey = stored('shared')
      ..hasTranscriptionKey = stored('transcription')
      ..hasChatKey = stored('chat')
      ..hasEmbeddingKey = stored('embedding')
      ..hasImageKey = stored('image');
    _removed.clear();
    for (var field in fields.values) {
      field.clear();
    }
  }

  /// Releases the fields.
  void dispose() {
    for (var field in fields.values) {
      field.dispose();
    }
  }
}
