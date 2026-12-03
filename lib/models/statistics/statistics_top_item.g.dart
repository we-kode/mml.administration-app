// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statistics_top_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatisticsTopItem _$StatisticsTopItemFromJson(Map<String, dynamic> json) =>
    StatisticsTopItem(
      id: json['id'] as String?,
      name: json['name'] as String?,
      detail: json['detail'] as String?,
      plays: (json['plays'] as num?)?.toInt() ?? 0,
      completedPlays: (json['completedPlays'] as num?)?.toInt() ?? 0,
      skips: (json['skips'] as num?)?.toInt() ?? 0,
      previousPlays: (json['previousPlays'] as num?)?.toInt() ?? 0,
      listenedSeconds: (json['listenedSeconds'] as num?)?.toInt() ?? 0,
      variants: (json['variants'] as num?)?.toInt() ?? 0,
    );
