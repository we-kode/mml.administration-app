// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statistics_timeline_point.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatisticsTimelinePoint _$StatisticsTimelinePointFromJson(
  Map<String, dynamic> json,
) => StatisticsTimelinePoint(
  date: DateTime.parse(json['date'] as String),
  plays: (json['plays'] as num?)?.toInt() ?? 0,
  listenedSeconds: (json['listenedSeconds'] as num?)?.toInt() ?? 0,
  activeListeners: (json['activeListeners'] as num?)?.toDouble() ?? 0,
  livestreamListeners: (json['livestreamListeners'] as num?)?.toDouble() ?? 0,
);
