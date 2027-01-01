// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transfer_progress.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TransferProgress _$TransferProgressFromJson(Map<String, dynamic> json) =>
    TransferProgress(
      instance: json['instance'] as String? ?? '',
      direction: (json['direction'] as num?)?.toInt() ?? 0,
      transferred: (json['transferred'] as num?)?.toInt() ?? 0,
      size: (json['size'] as num?)?.toInt() ?? 0,
      entryId: json['entryId'] as String?,
      recordId: json['recordId'] as String?,
    );
