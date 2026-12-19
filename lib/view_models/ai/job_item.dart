import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_job.dart';
import 'package:mml_admin/models/model_base.dart';
import 'package:mml_admin/types/ai_job_step.dart';

/// An AI job shown in the list of jobs with its state, step and progress. The
/// buttons on the right cancel the job and retry a failed job.
class AiJobItem extends ModelBase {
  /// The shown job.
  final AiJob job;

  /// Called when the failed job is started again. Null hides the action.
  final VoidCallback? onRetry;

  /// Called when the job is cancelled. Null hides the action.
  final VoidCallback? onCancel;

  /// Initializes the item.
  AiJobItem(this.job, {required this.onRetry, required this.onCancel})
    : super(isDeletable: false);

  @override
  String getDisplayDescription() => job.title;

  @override
  dynamic getIdentifier() => job.recordId;

  @override
  String? getSubtitle(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var state = job.running
        ? locales.aiJobRunning
        : job.failed
        ? locales.aiJobFailed
        : locales.aiJobPending;
    var progress = job.running && job.progress != null
        ? ' · ${(job.progress! * 100).round()} %'
        : '';
    var error = job.lastError == null ? '' : ' · ${job.lastError}';
    return '$state · ${_step(locales)}$progress$error';
  }

  @override
  Widget? getSubtitleWidget(BuildContext context) {
    var text = Text(
      getSubtitle(context)!.replaceAll('\n', ' '),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    if (!job.running) {
      return job.lastError == null
          ? text
          : Tooltip(message: job.lastError, child: text);
    }

    return Row(
      children: [
        SizedBox.square(
          dimension: 14,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            value: job.progress == null || job.progress == 0
                ? null
                : job.progress,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: text),
      ],
    );
  }

  @override
  String? getSubMetadata(BuildContext context) {
    return job.attempts > 0
        ? AppLocalizations.of(context)!.aiAttempts(job.attempts)
        : null;
  }

  @override
  Widget? getMetadataWidget(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    // Flat buttons keep the attempts below them within the row height.
    const density = VisualDensity(horizontal: -2, vertical: -4);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (job.failed && onRetry != null)
          IconButton(
            visualDensity: density,
            onPressed: onRetry,
            icon: const Icon(Symbols.replay),
            tooltip: locales.aiRetry,
          ),
        if (onCancel != null)
          IconButton(
            visualDensity: density,
            onPressed: onCancel,
            icon: const Icon(Symbols.cancel),
            tooltip: locales.aiCancelJob,
          ),
      ],
    );
  }

  @override
  Icon? getPrefixIcon(BuildContext context) {
    var colors = Theme.of(context).colorScheme;
    return job.running
        ? Icon(Symbols.autorenew, color: colors.primary)
        : job.failed
        ? Icon(Symbols.error, color: colors.error)
        : const Icon(Symbols.schedule);
  }

  String _step(AppLocalizations locales) => switch (job.step) {
    AiJobStep.transcribe => locales.aiStepTranscribe,
    AiJobStep.prepare => locales.aiStepPrepare,
    AiJobStep.title => locales.aiStepTitle,
    _ => locales.aiStepEmbed,
  };
}
