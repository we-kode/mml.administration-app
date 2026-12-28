// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_status.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AiStatus _$AiStatusFromJson(Map<String, dynamic> json) => AiStatus(
  enabled: json['enabled'] as bool,
  semanticSearch: json['semanticSearch'] as bool? ?? false,
  coverDesign: json['coverDesign'] as bool? ?? false,
  vectorStoreAvailable: json['vectorStoreAvailable'] as bool? ?? false,
);
