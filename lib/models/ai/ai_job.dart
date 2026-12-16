import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/types/ai_job_step.dart';

part 'ai_job.g.dart';

/// The pending or failed AI processing of a record.
@JsonSerializable(createToJson: false)
class AiJob {
  /// The processed record.
  final String recordId;

  /// The title of the record.
  final String title;

  /// The next step, see [AiJobStep].
  final int step;

  /// Number of failed attempts.
  final int attempts;

  /// Date when the job is processed next.
  final DateTime? nextAttemptAt;

  /// The last error or null.
  final String? lastError;

  /// Whether the job failed finally.
  final bool failed;

  /// Whether the job is processed right now.
  final bool running;

  /// Progress of the current [step] of a running job from 0 to 1 or null.
  final double? progress;

  /// Initializes the model.
  const AiJob({
    required this.recordId,
    this.title = '',
    this.step = AiJobStep.transcribe,
    this.attempts = 0,
    this.nextAttemptAt,
    this.lastError,
    this.failed = false,
    this.running = false,
    this.progress,
  });

  /// Converts a json object/map to the model.
  factory AiJob.fromJson(Map<String, dynamic> json) => _$AiJobFromJson(json);
}
