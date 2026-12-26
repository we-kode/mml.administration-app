// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'storage_usage.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StorageUsage _$StorageUsageFromJson(Map<String, dynamic> json) => StorageUsage(
  name: json['name'] as String? ?? '',
  totalBytes: (json['totalBytes'] as num?)?.toInt() ?? 0,
  usedBytes: (json['usedBytes'] as num?)?.toInt() ?? 0,
  usedPercent: (json['usedPercent'] as num?)?.toDouble() ?? 0.0,
);
