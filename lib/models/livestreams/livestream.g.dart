// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'livestream.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Livestream _$LivestreamFromJson(Map<String, dynamic> json) => Livestream(
  recordId: json['recordId'] as String?,
  title: json['title'] as String?,
  sourceType: Livestream._typeFromJson((json['sourceType'] as num?)?.toInt()),
  source: json['source'] == null
      ? null
      : LivestreamSource.fromJson(json['source'] as Map<String, dynamic>),
  kind: (json['kind'] as num?)?.toInt(),
  hasSecret: json['hasSecret'] as bool? ?? false,
  hasPushSecret: json['hasPushSecret'] as bool? ?? false,
  enabled: json['enabled'] as bool? ?? true,
  migrated: json['migrated'] as bool? ?? false,
  state: json['state'] == null
      ? LivestreamState.offline
      : LivestreamState.fromValue((json['state'] as num?)?.toInt()),
  listeners: (json['listeners'] as num?)?.toInt() ?? 0,
  fallbackListeners: (json['fallbackListeners'] as num?)?.toInt() ?? 0,
  restarts: (json['restarts'] as num?)?.toInt() ?? 0,
  lastError: json['lastError'] as String?,
  groups: (json['groups'] as List<dynamic>?)
      ?.map((e) => Group.fromJson(e as Map<String, dynamic>))
      .toList(),
  isDeletable: json['isDeletable'] as bool? ?? true,
);

Map<String, dynamic> _$LivestreamToJson(Livestream instance) =>
    <String, dynamic>{
      'isDeletable': instance.isDeletable,
      'recordId': ?instance.recordId,
      'title': ?instance.title,
      'sourceType': ?Livestream._typeToJson(instance.sourceType),
      'source': ?instance.source?.toJson(),
      'secret': ?instance.secret?.toJson(),
      'removeSecret': instance.removeSecret,
      'kind': ?instance.kind,
      'groups': instance.groups.map((e) => e.toJson()).toList(),
    };
