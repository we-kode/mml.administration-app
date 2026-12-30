import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/types/ai/ai_reasoning_mode.dart';

part 'ai_settings.g.dart';

/// Settings of the AI processing of the server. API keys are never loaded,
/// only whether they are set. A key is sent only if it was entered: null keeps
/// the stored key, an empty text removes it.
@JsonSerializable(includeIfNull: false)
class AiSettings {
  /// Context window used if the server sends none.
  static const int defaultContextTokens = 8192;

  /// Whether the AI processing is enabled.
  bool enabled;

  /// Whether titles are generated for records titled by their file name.
  bool titleGeneration;

  /// Whether one record is transcribed while another one is prepared.
  bool parallelProcessing;

  /// Whether all due records are transcribed first, then prepared, then
  /// titled and then embedded.
  bool stagedProcessing;

  /// Base URL of the shared API, which is used with its key for all models
  /// without an own endpoint, or null if the server does not support it.
  String? sharedEndpoint;

  /// The new API key of the shared API or null to keep it.
  @JsonKey(includeFromJson: false, includeToJson: true)
  String? sharedKey;

  /// Whether an API key of the shared API is stored.
  @JsonKey(includeToJson: false)
  bool hasSharedKey;

  /// Base URL of the transcription API.
  String transcriptionEndpoint;

  /// The transcription model.
  String transcriptionModel;

  /// The new API key of the transcription API or null to keep it.
  @JsonKey(includeFromJson: false, includeToJson: true)
  String? transcriptionKey;

  /// Whether an API key of the transcription API is stored.
  @JsonKey(includeToJson: false)
  bool hasTranscriptionKey;

  /// Optional language code of the recordings.
  String? transcriptionLanguage;

  /// Base URL of the chat API.
  String chatEndpoint;

  /// The chat model.
  String chatModel;

  /// The new API key of the chat API or null to keep it.
  @JsonKey(includeFromJson: false, includeToJson: true)
  String? chatKey;

  /// Whether an API key of the chat API is stored.
  @JsonKey(includeToJson: false)
  bool hasChatKey;

  /// The context window of the chat model in tokens.
  int contextTokens;

  /// How the reasoning is configured, see [AiReasoningMode].
  int reasoningMode;

  /// The reasoning effort level.
  String reasoningEffort;

  /// The selectable reasoning effort levels.
  @JsonKey(includeToJson: false)
  List<String> reasoningEfforts;

  /// Whether thinking is switched on.
  bool reasoningEnabled;

  /// Base URL of the embedding API.
  String embeddingEndpoint;

  /// The embedding model.
  String embeddingModel;

  /// The new API key of the embedding API or null to keep it.
  @JsonKey(includeFromJson: false, includeToJson: true)
  String? embeddingKey;

  /// Whether an API key of the embedding API is stored.
  @JsonKey(includeToJson: false)
  bool hasEmbeddingKey;

  /// Base URL of the image API.
  String imageEndpoint;

  /// The image model.
  String imageModel;

  /// The new API key of the image API or null to keep it.
  @JsonKey(includeFromJson: false, includeToJson: true)
  String? imageKey;

  /// Whether an API key of the image API is stored.
  @JsonKey(includeToJson: false)
  bool hasImageKey;

  /// Minimum cosine similarity of semantic search hits.
  double semanticThreshold;

  /// Whether the database supports the semantic search.
  @JsonKey(includeToJson: false)
  bool vectorStoreAvailable;

  /// Initializes the model.
  AiSettings({
    this.enabled = false,
    this.titleGeneration = false,
    this.parallelProcessing = false,
    this.stagedProcessing = false,
    this.sharedEndpoint,
    this.hasSharedKey = false,
    this.transcriptionEndpoint = '',
    this.transcriptionModel = '',
    this.hasTranscriptionKey = false,
    this.transcriptionLanguage,
    this.chatEndpoint = '',
    this.chatModel = '',
    this.hasChatKey = false,
    this.contextTokens = AiSettings.defaultContextTokens,
    this.reasoningMode = AiReasoningMode.modelDefault,
    this.reasoningEffort = 'medium',
    this.reasoningEfforts = const [],
    this.reasoningEnabled = false,
    this.embeddingEndpoint = '',
    this.embeddingModel = '',
    this.hasEmbeddingKey = false,
    this.imageEndpoint = '',
    this.imageModel = '',
    this.hasImageKey = false,
    this.semanticThreshold = 0.5,
    this.vectorStoreAvailable = false,
  });

  /// Converts a json object/map to the model.
  factory AiSettings.fromJson(Map<String, dynamic> json) =>
      _$AiSettingsFromJson(json);

  /// Converts the model to a json object/map.
  Map<String, dynamic> toJson() => _$AiSettingsToJson(this);
}
