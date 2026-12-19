// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'role.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Role _$RoleFromJson(Map<String, dynamic> json) => Role(
  id: (json['id'] as num?)?.toInt(),
  name: json['name'] as String?,
  permissions: (json['permissions'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  isProtected: json['isProtected'] as bool? ?? false,
  isDeletable: json['isDeletable'] as bool?,
);

Map<String, dynamic> _$RoleToJson(Role instance) => <String, dynamic>{
  'isDeletable': instance.isDeletable,
  'id': ?instance.id,
  'name': ?instance.name,
  'permissions': instance.permissions,
  'isProtected': instance.isProtected,
};
