// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_genre_setting.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AiGenreSetting _$AiGenreSettingFromJson(Map<String, dynamic> json) =>
    AiGenreSetting(
      genreId: json['genreId'] as String?,
      genreName: json['genreName'] as String?,
      transcribe: json['transcribe'] as bool? ?? false,
      templateId: json['templateId'] as String?,
      customPrompt: json['customPrompt'] as String?,
      customMode: (json['customMode'] as num?)?.toInt() ?? AiPromptMode.format,
      titleMode: (json['titleMode'] as num?)?.toInt(),
    );

Map<String, dynamic> _$AiGenreSettingToJson(AiGenreSetting instance) =>
    <String, dynamic>{
      'genreId': instance.genreId,
      'transcribe': instance.transcribe,
      'templateId': instance.templateId,
      'customPrompt': instance.customPrompt,
      'customMode': instance.customMode,
      'titleMode': ?instance.titleMode,
    };
