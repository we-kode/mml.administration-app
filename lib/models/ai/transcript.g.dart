// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transcript.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Transcript _$TranscriptFromJson(Map<String, dynamic> json) => Transcript(
  rawText: json['rawText'] as String? ?? '',
  preparedText: json['preparedText'] as String?,
  prompt: json['prompt'] as String?,
  editedAt: json['editedAt'] == null
      ? null
      : DateTime.parse(json['editedAt'] as String),
  segments:
      (json['segments'] as List<dynamic>?)
          ?.map((e) => TranscriptSegment.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$TranscriptToJson(Transcript instance) =>
    <String, dynamic>{
      'rawText': instance.rawText,
      'preparedText': ?instance.preparedText,
    };
