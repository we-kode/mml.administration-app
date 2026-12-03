// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statistics_kpis.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatisticsKpis _$StatisticsKpisFromJson(Map<String, dynamic> json) =>
    StatisticsKpis(
      plays: (json['plays'] as num?)?.toInt() ?? 0,
      completedPlays: (json['completedPlays'] as num?)?.toInt() ?? 0,
      skips: (json['skips'] as num?)?.toInt() ?? 0,
      listenedSeconds: (json['listenedSeconds'] as num?)?.toInt() ?? 0,
      livestreamStarts: (json['livestreamStarts'] as num?)?.toInt() ?? 0,
      livestreamSeconds: (json['livestreamSeconds'] as num?)?.toInt() ?? 0,
      distinctRecords: (json['distinctRecords'] as num?)?.toInt() ?? 0,
      catalogueRecords: (json['catalogueRecords'] as num?)?.toInt() ?? 0,
      averageActiveListeners:
          (json['averageActiveListeners'] as num?)?.toDouble() ?? 0,
      topTenPlays: (json['topTenPlays'] as num?)?.toInt() ?? 0,
      discoveredRecords: (json['discoveredRecords'] as num?)?.toInt(),
    );
