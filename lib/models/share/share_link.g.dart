// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'share_link.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShareLink _$ShareLinkFromJson(Map<String, dynamic> json) => ShareLink(
  id: json['id'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  expiresAt: DateTime.parse(json['expiresAt'] as String),
  singleUse: json['singleUse'] as bool,
  allowListening: json['allowListening'] as bool? ?? false,
  recordCount: (json['recordCount'] as num).toInt(),
);
