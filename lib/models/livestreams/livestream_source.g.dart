// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'livestream_source.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LivestreamSource _$LivestreamSourceFromJson(Map<String, dynamic> json) =>
    LivestreamSource(
      url: json['url'] as String?,
      device: json['device'] as String?,
      inputs: (json['inputs'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
      channel: json['channel'] as String?,
      headerName: json['headerName'] as String?,
      queryName: json['queryName'] as String?,
      onDemand: json['onDemand'] as bool? ?? false,
    );

Map<String, dynamic> _$LivestreamSourceToJson(LivestreamSource instance) =>
    <String, dynamic>{
      'url': ?instance.url,
      'device': ?instance.device,
      'inputs': ?instance.inputs,
      'channel': ?instance.channel,
      'headerName': ?instance.headerName,
      'queryName': ?instance.queryName,
      'onDemand': instance.onDemand,
    };
