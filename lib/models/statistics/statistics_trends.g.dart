// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statistics_trends.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatisticsTrends _$StatisticsTrendsFromJson(
  Map<String, dynamic> json,
) => StatisticsTrends(
  rising:
      (json['rising'] as List<dynamic>?)
          ?.map((e) => StatisticsTopItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  falling:
      (json['falling'] as List<dynamic>?)
          ?.map((e) => StatisticsTopItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);
