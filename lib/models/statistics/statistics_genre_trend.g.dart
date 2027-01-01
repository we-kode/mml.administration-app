// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statistics_genre_trend.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatisticsGenreTrend _$StatisticsGenreTrendFromJson(
  Map<String, dynamic> json,
) => StatisticsGenreTrend(
  buckets:
      (json['buckets'] as List<dynamic>?)
          ?.map((e) => DateTime.parse(e as String))
          .toList() ??
      const [],
  totals:
      (json['totals'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const [],
  genres:
      (json['genres'] as List<dynamic>?)
          ?.map(
            (e) => StatisticsGenreSeries.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
);
