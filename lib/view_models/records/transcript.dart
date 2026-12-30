import 'dart:async';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/extensions/common/file_name.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/transcript.dart';
import 'package:mml_admin/services/ai/ai.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/services/ai/transcript_export.dart';
import 'package:mml_admin/types/roles/permissions.dart';

/// View model of the transcript tab, in which an admin reads and edits the
/// transcript of a record.
class TranscriptViewModel extends ChangeNotifier {
  final MessengerService _messengerService = MessengerService.getInstance();

  final AiService _service;

  final PermissionService _permissions = PermissionService.getInstance();

  /// Whether the transcript can be changed.
  bool get canEdit => _permissions.can([Permissions.transcriptsEdit]);

  /// Whether the transcript can be exported.
  bool get canExport => _permissions.can([Permissions.transcriptsExport]);

  /// Whether the record can be processed again.
  bool get canReprocess => _permissions.can([Permissions.aiJobsReprocess]);

  /// The record of the transcript.
  final String recordId;

  /// Locales of the application.
  late AppLocalizations locales;

  /// The loaded transcript or null if the record has none yet.
  Transcript? transcript;

  /// Whether the transcript was loaded.
  bool loaded = false;

  /// Whether the admin changed the texts of the transcript.
  bool get changed =>
      loaded &&
      canEdit &&
      (raw.text != (transcript?.rawText ?? '') ||
          prepared.text != (transcript?.preparedText ?? ''));

  /// The edited prepared text.
  final TextEditingController prepared = TextEditingController();

  /// The edited original text.
  final TextEditingController raw = TextEditingController();

  /// Interval in which the state of the processing is loaded.
  static const Duration watchInterval = Duration(seconds: 3);

  /// Whether the record is processed or waits for its processing.
  bool processing = false;

  /// Called after the record was processed and the texts are updated.
  final Future<void> Function()? onProcessed;

  /// Called directly after new texts of the server were shown.
  final VoidCallback? onReloaded;

  Timer? _timer;
  bool _checking = false;
  bool _disposed = false;

  /// Number of processings started here, so an older state is ignored.
  int _started = 0;

  /// Initializes the view model of the record with the [recordId].
  TranscriptViewModel(
    this.recordId, {
    AiService? service,
    this.onProcessed,
    this.onReloaded,
  }) : _service = service ?? AiService.getInstance();

  /// Watches the processing of the record until the form is closed and shows
  /// the new texts, when it is finished.
  Future<void> watch() async {
    _timer ??= Timer.periodic(watchInterval, (_) => checkProcessing());
    await checkProcessing();
  }

  /// Loads whether the record is processed.
  @visibleForTesting
  Future<void> checkProcessing() async {
    if (_checking || _disposed) {
      return;
    }

    _checking = true;
    try {
      var started = _started;
      var state = await _service.isProcessing(recordId);
      if (_disposed || started != _started) {
        return;
      }

      if (state == null) {
        _timer?.cancel();
      }
      var finished = processing && state != true;
      if (processing != (state ?? false)) {
        processing = state ?? false;
        notifyListeners();
      }
      if (finished) {
        await _update();
      }
    } catch (_) {
      // The state is loaded again.
    } finally {
      _checking = false;
    }
  }

  /// Shows the texts of the processed record. Unsaved changes of the admin
  /// are kept.
  Future<void> _update() async {
    if (loaded) {
      var current = await _service.transcript(recordId);
      if (_disposed) {
        return;
      }

      if (changed) {
        _messengerService.showMessage(locales.transcriptChangesKept);
      } else {
        _show(current);
        onReloaded?.call();
        notifyListeners();
      }
    }
    await onProcessed?.call();
  }

  void _show(Transcript? current) {
    transcript = current;
    prepared.text = current?.preparedText ?? '';
    raw.text = current?.rawText ?? '';
  }

  /// Loads the transcript.
  Future<bool> init(BuildContext context) async {
    locales = AppLocalizations.of(context)!;
    try {
      _show(await _service.transcript(recordId));
      loaded = true;
      return true;
    } catch (_) {
      // Errors are shown by the api service.
      return false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    prepared.dispose();
    raw.dispose();
    super.dispose();
  }

  /// Saves the edited transcript as part of saving the record. Errors are
  /// shown by the api service and thrown.
  Future<void> save() async {
    await _service.saveTranscript(
      recordId,
      Transcript(
        rawText: raw.text,
        preparedText: prepared.text.trim().isEmpty ? null : prepared.text,
      ),
    );
    transcript = await _service.transcript(recordId);
    notifyListeners();
  }

  /// Exports the prepared text, or the original text if none is prepared, of
  /// the record with the [title] as formatted PDF to a file the admin selects.
  Future<void> exportPdf(String title) async {
    var text = prepared.text.trim().isEmpty ? raw.text : prepared.text;
    Uint8List? bytes;
    try {
      bytes = await withProgress(
        () => TranscriptExport.pdfInBackground(title, text, lightColorScheme),
      );
    } catch (e) {
      _messengerService.showMessage(
        _messengerService.unexpectedError(e.toString()),
      );
    }

    if (bytes == null) {
      return;
    }

    var name = title.toFileName();
    var location = await getSaveLocation(
      suggestedName: '${name.isEmpty ? locales.transcript : name}.pdf',
    );
    if (location == null) {
      return;
    }

    await XFile.fromData(bytes).saveTo(location.path);
    _messengerService.showMessage(locales.transcriptExported);
  }

  /// Processes the record again. A transcript changed by an admin is only
  /// replaced after confirmation.
  Future<void> reprocess(BuildContext context) async {
    var edited = transcript?.isEdited ?? false;
    if (edited &&
        !await showConfirmDialog(
          context,
          title: locales.transcriptReprocess,
          message: locales.transcriptReprocessQuestion,
          action: locales.transcriptReprocess,
        )) {
      return;
    }

    try {
      await _service.reprocess([recordId], force: edited);
      if (_disposed) {
        return;
      }

      _started++;
      if (_timer?.isActive ?? false) {
        processing = true;
        notifyListeners();
      }
      _messengerService.showMessage(locales.transcriptReprocessStarted);
    } catch (_) {
      // Errors are shown by the api service.
    }
  }
}
