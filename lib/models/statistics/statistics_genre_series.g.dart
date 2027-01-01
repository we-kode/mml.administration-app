// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statistics_genre_series.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatisticsGenreSeries _$StatisticsGenreSeriesFromJson(
  Map<String, dynamic> json,
) => StatisticsGenreSeries(
  id: json['id'] as String,
  name: json['name'] as String,
  plays:
      (json['plays'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const [],
);
