import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/types/permissions.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_job_filter.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/services/ai.dart';
import 'package:mml_admin/services/messenger.dart';
import 'package:mml_admin/view_models/ai/job_item.dart';

/// View model of the list of AI jobs, which is updated live.
class AiJobsViewModel extends ChangeNotifier {
  /// Interval in which the jobs are loaded again.
  static const Duration refreshInterval = Duration(seconds: 3);

  final PermissionService _permissions = PermissionService.getInstance();

  /// Whether records can be processed again.
  bool get canReprocess => _permissions.can([Permissions.aiJobsReprocess]);

  final AiService _service;

  Timer? _timer;

  /// Filter of the jobs.
  final AiJobFilter filter = AiJobFilter();

  /// Notifies when the jobs should be loaded again.
  final ValueNotifier<int> refresh = ValueNotifier(0);

  /// Initializes the view model with the [service] to use and loads the jobs
  /// again every [refreshInterval].
  AiJobsViewModel({AiService? service})
    : _service = service ?? AiService.getInstance() {
    _timer = Timer.periodic(refreshInterval, (_) => refresh.value++);
  }

  @override
  void dispose() {
    _timer?.cancel();
    filter.dispose();
    refresh.dispose();
    super.dispose();
  }

  /// Loads the jobs whose record title contains the [filter].
  Future<ModelList> load({
    String? filter,
    int? offset,
    int? take,
    dynamic subfilter,
  }) async {
    var (jobs, count) = await _service.jobs(
      failedOnly: this.filter.failedOnly,
      filter: filter,
      offset: offset ?? 0,
      take: take ?? AiService.jobPageSize,
    );
    return ModelList(
      [
        for (var job in jobs)
          AiJobItem(
            job,
            onRetry: _permissions.can([Permissions.aiJobsStart])
                ? () => retry(job.recordId)
                : null,
            onCancel: _permissions.can([Permissions.aiJobsCancel])
                ? () => cancel(job.recordId)
                : null,
          ),
      ],
      offset ?? 0,
      count,
    );
  }

  /// Makes the failed job of the record with the [recordId] due again.
  Future<void> retry(String recordId) async {
    try {
      await _service.retry(recordId);
    } catch (_) {
      // Errors are shown by the api service.
    } finally {
      refresh.value++;
    }
  }

  /// Cancels the job of the record with the [recordId]. A running job is
  /// stopped.
  Future<void> cancel(String recordId) async {
    try {
      await _service.cancel(recordId);
    } catch (_) {
      // Errors are shown by the api service.
    } finally {
      refresh.value++;
    }
  }

  /// Creates jobs for the existing records of the transcribed genres.
  Future<void> backfill(AppLocalizations locales) async {
    try {
      var count = await _service.backfill();
      MessengerService.getInstance().showMessage(locales.aiBackfillDone(count));
      refresh.value++;
    } catch (_) {
      // Errors are shown by the api service.
    }
  }
}
