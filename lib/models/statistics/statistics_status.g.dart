// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statistics_status.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatisticsStatus _$StatisticsStatusFromJson(Map<String, dynamic> json) =>
    StatisticsStatus(
      enabled: json['enabled'] as bool,
      retentionDays: (json['retentionDays'] as num).toInt(),
      years: (json['years'] as num).toInt(),
      firstDay: json['firstDay'] == null
          ? null
          : DateTime.parse(json['firstDay'] as String),
      firstYear: (json['firstYear'] as num?)?.toInt(),
    );
