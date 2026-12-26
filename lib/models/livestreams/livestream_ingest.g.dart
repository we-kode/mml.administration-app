// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'livestream_ingest.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LivestreamIngest _$LivestreamIngestFromJson(Map<String, dynamic> json) =>
    LivestreamIngest(
      whip: json['whip'] as String,
      icecast: json['icecast'] as String,
      rtmp: (json['rtmp'] as num?)?.toInt(),
      srt: (json['srt'] as num?)?.toInt(),
    );
