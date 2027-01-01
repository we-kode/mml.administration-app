// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_tag_filter.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientTagFilter _$ClientTagFilterFromJson(Map<String, dynamic> json) =>
    ClientTagFilter(
        groups: (json['groups'] as List<dynamic>?)
            ?.map((e) => e as String)
            .toList(),
        onlyNew: json['onlyNew'] as bool? ?? false,
        inactive: json['inactive'] as bool? ?? false,
        online: json['online'] as bool? ?? false,
        pending: json['pending'] as bool? ?? false,
      )
      ..isGrouped = json['isGrouped'] as bool
      ..inverted = (json['inverted'] as List<dynamic>)
          .map((e) => e as String)
          .toList();

Map<String, dynamic> _$ClientTagFilterToJson(ClientTagFilter instance) =>
    <String, dynamic>{
      'isGrouped': instance.isGrouped,
      'inverted': instance.inverted,
      'groups': instance.groups,
      'onlyNew': instance.onlyNew,
      'inactive': instance.inactive,
      'online': instance.online,
      'pending': instance.pending,
    };
