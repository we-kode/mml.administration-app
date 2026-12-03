// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statistics_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatisticsSummary _$StatisticsSummaryFromJson(Map<String, dynamic> json) =>
    StatisticsSummary(
      current: StatisticsKpis.fromJson(json['current'] as Map<String, dynamic>),
      previous: StatisticsKpis.fromJson(
        json['previous'] as Map<String, dynamic>,
      ),
    );
