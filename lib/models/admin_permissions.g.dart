// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_permissions.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminPermissions _$AdminPermissionsFromJson(Map<String, dynamic> json) =>
    AdminPermissions(
      permissions:
          (json['permissions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      isSuperadmin: json['isSuperadmin'] as bool? ?? false,
    );

Map<String, dynamic> _$AdminPermissionsToJson(AdminPermissions instance) =>
    <String, dynamic>{
      'permissions': instance.permissions,
      'isSuperadmin': instance.isSuperadmin,
    };
