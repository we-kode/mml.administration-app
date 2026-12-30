import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/progress_ring.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_job.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/types/ai/ai_job_step.dart';

/// An AI job shown in the list of jobs with its state, step and progress. Its
/// context menu cancels the job and retries a failed job.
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
    var error = job.lastError == null ? '' : ' · ${job.lastError}';
    return '$state · ${_step(locales)}$error';
  }

  @override
  Widget? getSubtitleWidget(BuildContext context) {
    var text = Text(
      getSubtitle(context)!.replaceAll('\n', ' '),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    return job.lastError == null
        ? text
        : Tooltip(message: job.lastError, child: text);
  }

  @override
  String? getSubMetadata(BuildContext context) {
    return job.attempts > 0
        ? AppLocalizations.of(context)!.aiAttempts(job.attempts)
        : null;
  }

  @override
  List<(IconData, String, VoidCallback)> getItemActions(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return [
      if (job.failed && onRetry != null)
        (Symbols.replay, locales.aiRetry, onRetry!),
      if (onCancel != null) (Symbols.cancel, locales.aiCancelJob, onCancel!),
    ];
  }

  @override
  bool get framedAvatar => false;

  @override
  Widget? getAvatar(BuildContext context) {
    return job.running
        ? Center(child: ProgressRing(value: job.progress ?? 0))
        : null;
  }

  @override
  Icon? getPrefixIcon(BuildContext context) {
    var colors = Theme.of(context).colorScheme;
    return job.failed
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
