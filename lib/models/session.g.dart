// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Session _$SessionFromJson(Map<String, dynamic> json) => Session(
  id: json['id'] as String,
  deviceInfo: json['deviceInfo'] as String?,
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.tryParse(json['createdAt'] as String),
  lastActivity: json['lastActivity'] == null
      ? null
      : DateTime.tryParse(json['lastActivity'] as String),
  isCurrent: json['isCurrent'] as bool? ?? false,
);
