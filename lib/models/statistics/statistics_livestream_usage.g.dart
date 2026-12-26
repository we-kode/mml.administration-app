// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statistics_livestream_usage.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatisticsLivestreamUsage _$StatisticsLivestreamUsageFromJson(
  Map<String, dynamic> json,
) => StatisticsLivestreamUsage(
  id: json['id'] as String,
  name: json['name'] as String?,
  peakListeners: (json['peakListeners'] as num?)?.toInt() ?? 0,
  averageListeners: (json['averageListeners'] as num?)?.toDouble() ?? 0.0,
  fallbackShare: (json['fallbackShare'] as num?)?.toDouble() ?? 0.0,
  averageClientsPerDay:
      (json['averageClientsPerDay'] as num?)?.toDouble() ?? 0.0,
  averageMinutesPerClient:
      (json['averageMinutesPerClient'] as num?)?.toDouble() ?? 0.0,
  availability: (json['availability'] as num?)?.toDouble() ?? 0.0,
);
