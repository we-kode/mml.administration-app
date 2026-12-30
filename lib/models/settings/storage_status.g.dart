// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'storage_status.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StorageStatus _$StorageStatusFromJson(Map<String, dynamic> json) =>
    StorageStatus(
      storages:
          (json['storages'] as List<dynamic>?)
              ?.map((e) => StorageUsage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      warningThresholdPercent:
          (json['warningThresholdPercent'] as num?)?.toInt() ?? 90,
    );
