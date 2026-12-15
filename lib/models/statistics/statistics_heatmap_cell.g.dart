// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statistics_heatmap_cell.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatisticsHeatmapCell _$StatisticsHeatmapCellFromJson(
  Map<String, dynamic> json,
) => StatisticsHeatmapCell(
  row: (json['row'] as num).toInt(),
  column: (json['column'] as num).toInt(),
  plays: (json['plays'] as num?)?.toInt() ?? 0,
  listenedSeconds: (json['listenedSeconds'] as num?)?.toInt() ?? 0,
  averageListeners: (json['averageListeners'] as num?)?.toDouble() ?? 0,
  averageLivestreamListeners:
      (json['averageLivestreamListeners'] as num?)?.toDouble() ?? 0,
);
