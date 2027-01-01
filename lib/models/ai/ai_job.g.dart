// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_job.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AiJob _$AiJobFromJson(Map<String, dynamic> json) => AiJob(
  recordId: json['recordId'] as String,
  title: json['title'] as String? ?? '',
  step: (json['step'] as num?)?.toInt() ?? AiJobStep.transcribe,
  attempts: (json['attempts'] as num?)?.toInt() ?? 0,
  nextAttemptAt: json['nextAttemptAt'] == null
      ? null
      : DateTime.parse(json['nextAttemptAt'] as String),
  lastError: json['lastError'] as String?,
  failed: json['failed'] as bool? ?? false,
  running: json['running'] as bool? ?? false,
  progress: (json['progress'] as num?)?.toDouble(),
);
