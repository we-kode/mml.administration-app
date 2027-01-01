// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AiSettings _$AiSettingsFromJson(Map<String, dynamic> json) => AiSettings(
  enabled: json['enabled'] as bool? ?? false,
  titleGeneration: json['titleGeneration'] as bool? ?? false,
  parallelProcessing: json['parallelProcessing'] as bool? ?? false,
  stagedProcessing: json['stagedProcessing'] as bool? ?? false,
  sharedEndpoint: json['sharedEndpoint'] as String?,
  hasSharedKey: json['hasSharedKey'] as bool? ?? false,
  transcriptionEndpoint: json['transcriptionEndpoint'] as String? ?? '',
  transcriptionModel: json['transcriptionModel'] as String? ?? '',
  hasTranscriptionKey: json['hasTranscriptionKey'] as bool? ?? false,
  transcriptionLanguage: json['transcriptionLanguage'] as String?,
  chatEndpoint: json['chatEndpoint'] as String? ?? '',
  chatModel: json['chatModel'] as String? ?? '',
  hasChatKey: json['hasChatKey'] as bool? ?? false,
  contextTokens:
      (json['contextTokens'] as num?)?.toInt() ??
      AiSettings.defaultContextTokens,
  reasoningMode:
      (json['reasoningMode'] as num?)?.toInt() ?? AiReasoningMode.modelDefault,
  reasoningEffort: json['reasoningEffort'] as String? ?? 'medium',
  reasoningEfforts:
      (json['reasoningEfforts'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  reasoningEnabled: json['reasoningEnabled'] as bool? ?? false,
  embeddingEndpoint: json['embeddingEndpoint'] as String? ?? '',
  embeddingModel: json['embeddingModel'] as String? ?? '',
  hasEmbeddingKey: json['hasEmbeddingKey'] as bool? ?? false,
  imageEndpoint: json['imageEndpoint'] as String? ?? '',
  imageModel: json['imageModel'] as String? ?? '',
  hasImageKey: json['hasImageKey'] as bool? ?? false,
  semanticThreshold: (json['semanticThreshold'] as num?)?.toDouble() ?? 0.5,
  vectorStoreAvailable: json['vectorStoreAvailable'] as bool? ?? false,
);

Map<String, dynamic> _$AiSettingsToJson(AiSettings instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'titleGeneration': instance.titleGeneration,
      'parallelProcessing': instance.parallelProcessing,
      'stagedProcessing': instance.stagedProcessing,
      'sharedEndpoint': ?instance.sharedEndpoint,
      'sharedKey': ?instance.sharedKey,
      'transcriptionEndpoint': instance.transcriptionEndpoint,
      'transcriptionModel': instance.transcriptionModel,
      'transcriptionKey': ?instance.transcriptionKey,
      'transcriptionLanguage': ?instance.transcriptionLanguage,
      'chatEndpoint': instance.chatEndpoint,
      'chatModel': instance.chatModel,
      'chatKey': ?instance.chatKey,
      'contextTokens': instance.contextTokens,
      'reasoningMode': instance.reasoningMode,
      'reasoningEffort': instance.reasoningEffort,
      'reasoningEnabled': instance.reasoningEnabled,
      'embeddingEndpoint': instance.embeddingEndpoint,
      'embeddingModel': instance.embeddingModel,
      'embeddingKey': ?instance.embeddingKey,
      'imageEndpoint': instance.imageEndpoint,
      'imageModel': instance.imageModel,
      'imageKey': ?instance.imageKey,
      'semanticThreshold': instance.semanticThreshold,
    };
