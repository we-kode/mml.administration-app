// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_prompt_template.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AiPromptTemplate _$AiPromptTemplateFromJson(Map<String, dynamic> json) =>
    AiPromptTemplate(
      templateId: json['templateId'] as String?,
      name: json['name'] as String? ?? '',
      prompt: json['prompt'] as String? ?? '',
      mode: (json['mode'] as num?)?.toInt() ?? AiPromptMode.format,
      builtIn: json['builtIn'] as bool? ?? false,
    );

Map<String, dynamic> _$AiPromptTemplateToJson(AiPromptTemplate instance) =>
    <String, dynamic>{
      'templateId': ?instance.templateId,
      'name': instance.name,
      'prompt': instance.prompt,
      'mode': instance.mode,
    };
