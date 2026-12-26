// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'livestream_capabilities.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LivestreamCapabilities _$LivestreamCapabilitiesFromJson(
  Map<String, dynamic> json,
) => LivestreamCapabilities(
  whep: json['whep'] as String,
  ingest: json['ingest'] == null
      ? null
      : LivestreamIngest.fromJson(json['ingest'] as Map<String, dynamic>),
);
