// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_statistics_day.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientStatisticsDay _$ClientStatisticsDayFromJson(Map<String, dynamic> json) =>
    ClientStatisticsDay(
      date: DateTime.parse(json['day'] as String),
      total: (json['total'] as num?)?.toInt() ?? 0,
      registered: (json['registered'] as num?)?.toInt() ?? 0,
      deletedByAdmin: (json['deletedByAdmin'] as num?)?.toInt() ?? 0,
      deletedByClient: (json['deletedByClient'] as num?)?.toInt() ?? 0,
      active: (json['active'] as num?)?.toInt() ?? 0,
    );
