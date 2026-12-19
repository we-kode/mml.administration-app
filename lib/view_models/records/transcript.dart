import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/components/progress_indicator.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/transcript.dart';
import 'package:mml_admin/services/ai.dart';
import 'package:mml_admin/services/messenger.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/services/transcript_export.dart';
import 'package:mml_admin/types/permissions.dart';

/// View model of the dialog, in which an admin reads and edits the transcript
/// of a record.
class TranscriptViewModel extends ChangeNotifier {
  final MessengerService _messengerService = MessengerService.getInstance();
  final RouterService _routerService = RouterService.getInstance();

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

  /// The edited prepared text.
  final TextEditingController prepared = TextEditingController();

  /// The edited original text.
  final TextEditingController raw = TextEditingController();

  /// Initializes the view model of the record with the [recordId].
  TranscriptViewModel(this.recordId, {AiService? service})
    : _service = service ?? AiService.getInstance();

  /// Loads the transcript.
  Future<bool> init(BuildContext context) async {
    locales = AppLocalizations.of(context)!;
    try {
      transcript = await _service.transcript(recordId);
      prepared.text = transcript?.preparedText ?? '';
      raw.text = transcript?.rawText ?? '';
      return true;
    } catch (_) {
      // Errors are shown by the api service.
      return false;
    }
  }

  @override
  void dispose() {
    prepared.dispose();
    raw.dispose();
    super.dispose();
  }

  /// Saves the edited transcript and closes the dialog.
  Future<void> save(BuildContext context) async {
    var nav = Navigator.of(context);
    showProgressIndicator();
    try {
      await _service.saveTranscript(
        recordId,
        Transcript(
          rawText: raw.text,
          preparedText: prepared.text.trim().isEmpty ? null : prepared.text,
        ),
      );
      nav.pop();
    } catch (_) {
      // Errors are shown by the api service.
    } finally {
      _routerService.navigatorKey.currentState!.pop();
    }
  }

  /// Exports the prepared text, or the original text if none is prepared, of
  /// the record with the [title] as formatted PDF to a file the admin selects.
  Future<void> exportPdf(String title) async {
    var text = prepared.text.trim().isEmpty ? raw.text : prepared.text;
    showProgressIndicator();
    Uint8List? bytes;
    try {
      bytes = await TranscriptExport.pdfInBackground(
        title,
        text,
        lightColorScheme,
      );
    } catch (e) {
      _messengerService.showMessage(
        _messengerService.unexpectedError(e.toString()),
      );
    } finally {
      _routerService.navigatorKey.currentState!.pop();
    }

    if (bytes == null) {
      return;
    }

    var name = title.replaceAll(
      RegExp(r'[^\p{L}\p{N}_-]+', unicode: true),
      '_',
    );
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
    var nav = Navigator.of(context);
    var edited = transcript?.isEdited ?? false;
    if (edited &&
        !(await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(locales.transcriptReprocess),
                content: Text(locales.transcriptReprocessQuestion),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(locales.cancel),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(locales.transcriptReprocess),
                  ),
                ],
              ),
            ) ??
            false)) {
      return;
    }

    try {
      await _service.reprocess([recordId], force: edited);
      _messengerService.showMessage(locales.transcriptReprocessStarted);
      nav.pop();
    } catch (_) {
      // Errors are shown by the api service.
    }
  }
}
