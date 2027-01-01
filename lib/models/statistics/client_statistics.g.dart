// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_statistics.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientStatistics _$ClientStatisticsFromJson(Map<String, dynamic> json) =>
    ClientStatistics(
      total: (json['total'] as num?)?.toInt() ?? 0,
      active: (json['active'] as num?)?.toInt() ?? 0,
      activeDays: (json['activeDays'] as num?)?.toInt() ?? 30,
      countedSince: json['countedSince'] == null
          ? null
          : DateTime.parse(json['countedSince'] as String),
      days:
          (json['days'] as List<dynamic>?)
              ?.map(
                (e) => ClientStatisticsDay.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      ios: (json['ios'] as num?)?.toInt() ?? 0,
      android: (json['android'] as num?)?.toInt() ?? 0,
      sharingStatistics: (json['sharingStatistics'] as num?)?.toInt(),
    );
