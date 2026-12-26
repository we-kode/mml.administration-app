import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/federation/record_sync_info.dart';
import 'package:mml_admin/models/federation/sync_direction.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/models/record.dart';
import 'package:mml_admin/services/federation.dart';
import 'package:mml_admin/services/federation_events.dart';
import 'package:mml_admin/services/group.dart';
import 'package:mml_admin/services/messenger.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/services/record.dart';
import 'package:mml_admin/view_models/backend_errors.dart';
import 'package:mml_admin/view_models/records/transcript.dart';
import 'package:mml_admin/types/permissions.dart';
import 'package:mml_admin/services/sync.dart';
import 'package:mml_admin/view_models/records/overview.dart';
import 'package:mml_admin/view_models/sync/overview.dart';

/// View model for the edit record screen.
class RecordEditViewModel extends ChangeNotifier with BackendErrors {
  final FederationService _federationService = FederationService.getInstance();
  final MessengerService _messengerService = MessengerService.getInstance();

  /// [Recordservice] used to load data for the record editing screen.
  final RecordService _service = RecordService.getInstance();

  TranscriptViewModel? _transcript;

  /// Transcript of the record, which is saved with the record.
  TranscriptViewModel get transcript =>
      _transcript ??= TranscriptViewModel(record.recordId!);

  /// [GroupService] used to load data for the groups of the client editing
  /// screen.
  final GroupService _groupService = GroupService.getInstance();

  /// Key of the user edit form.
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// Current build context.
  late BuildContext _context;

  /// Locales of the application.
  late AppLocalizations locales;

  /// The record to be edited
  late Record record;

  /// Flag that indicates whether the record is successful loaded.
  bool loadedSuccessfully = false;

  /// The running instance or null if the server does not support the
  /// synchronization.
  String? instance;

  /// The synchronization details of the record.
  RecordSyncInfo sync = RecordSyncInfo();

  StreamSubscription<FederationEvent>? _events;

  /// Returns whether the record is editable or not.
  bool get isEditable => record.isLegacy || instance == record.ownerInstance;

  /// Whether the metadata and the cover may be changed by the admin.
  bool get canEditMetadata =>
      isEditable && _permissions.can([Permissions.recordsEdit]);

  /// Whether the admin may lock the record.
  bool get canLock => _permissions.can([Permissions.recordsLock]);

  /// Whether the admin may change the groups of the record.
  bool get canAssignGroups =>
      _permissions.can([Permissions.recordsAssignGroups]);

  /// Whether the admin may synchronize the record with partner instances.
  bool get canSync => _permissions.can([Permissions.recordsSync]);

  /// Whether the admin may open the transcript.
  bool get canViewTranscript => _permissions.can([Permissions.transcriptsView]);

  /// Whether the admin may save changes of the record.
  bool get canSave => canEditMetadata || canLock || canAssignGroups;

  final PermissionService _permissions = PermissionService.getInstance();

  /// Returns whether the server supports the synchronization.
  bool get isSyncSupported => instance != null;

  /// The new cover chosen by the user or null, if the cover is not replaced.
  Uint8List? newCover;

  /// Whether the user removed the cover.
  bool coverRemoved = false;

  /// Returns whether the cover of the record can be changed.
  bool get canChangeCover => canEditMetadata && !record.isLegacy;

  /// Returns whether the record has a cover after saving.
  bool get hasCover =>
      newCover != null ||
      (!coverRemoved && (record.cover?.isNotEmpty ?? false));

  /// Initialize the edit record view model.
  Future<bool> init(BuildContext context, String? recordId) async {
    _context = context;
    locales = AppLocalizations.of(context)!;
    return loadForm(context, () async {
      instance = await SyncService.getInstance().get();
      record = await _service.getRecord(recordId!);
      if (isSyncSupported) {
        try {
          sync = await _federationService.getRecordSync(recordId);
          _events ??= FederationEventService.getInstance().events.listen(
            _updateProgress,
          );
        } catch (e) {
          // The record can be edited without the synchronization details.
        }
      }
      loadedSuccessfully = true;
      notifyListeners();
    });
  }

  /// Validates the given [title] and returns an error message or null if
  /// the [title] is valid.
  String? validateTitle(String? title) {
    return (record.title ?? '').isNotEmpty ? null : locales.invalidTitle;
  }

  /// Updates the record or aborts, if the user cancels the operation.
  Future<void> saveRecord() async {
    var nav = Navigator.of(_context);

    if (!loadedSuccessfully || !formKey.currentState!.validate()) {
      return;
    }

    formKey.currentState!.save();

    var shouldClose = false;

    try {
      await _service.updateRecord(
        record,
        cover: newCover,
        removeCover: coverRemoved,
      );
      if (_transcript?.changed ?? false) {
        await _transcript!.save();
      }
      shouldClose = true;
    } on DioException catch (e) {
      var statusCode = e.response?.statusCode;

      if (statusCode == HttpStatus.badRequest) {
        _messengerService.showMessage(locales.invalidCover);
      } else if (statusCode == HttpStatus.notFound) {
        _messengerService.showMessage(_messengerService.notFound);
        shouldClose = true;
      }
    } finally {
      if (shouldClose) {
        nav.pop(true);
      }
    }
  }

  /// Lets the user choose a JPEG or PNG image as new cover.
  Future<void> pickCover() async {
    var file = await RecordsViewModel.pick(
      () => openFile(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'JPEG/PNG',
            extensions: ['jpg', 'jpeg', 'png'],
            uniformTypeIdentifiers: ['public.jpeg', 'public.png'],
            mimeTypes: ['image/jpeg', 'image/png'],
          ),
        ],
        confirmButtonText: locales.changeCover,
      ),
    );
    if (file == null) {
      return;
    }

    newCover = await file.readAsBytes();
    coverRemoved = false;
    notifyListeners();
  }

  /// Removes the cover of the record when saving.
  Future<void> removeCover() async {
    newCover = null;
    coverRemoved = true;
    notifyListeners();
  }

  /// Returns the artists of the records, whose names contain the [text].
  Future<ModelList> getArtists(String text) =>
      _service.getArtists(text, 0, _suggestionsTake);

  /// Returns the albums of the records, whose names contain the [text].
  Future<ModelList> getAlbums(String text) =>
      _service.getAlbums(text, 0, _suggestionsTake);

  /// Returns the genres of the records, whose names contain the [text].
  Future<ModelList> getGenres(String text) =>
      _service.getGenres(text, 0, _suggestionsTake);

  /// Returns the languages of the records.
  Future<ModelList> getLanguages() =>
      _service.getLanguages(null, 0, _languagesTake);

  /// Loads all groups from the server.

  Future<ModelList> getGroups() async {
    return await _groupService.getMediaGroups(null, 0, -1);
  }

  /// Synchronizes the record with the partner instances the admin selects,
  /// even if its synchronization was revoked, and shows the result.
  Future<void> synchronize() async {
    await synchronizeRecords(_context, recordIds: [record.recordId!]);
    await _reloadSync();
  }

  /// The partner instances the record is sent to or is being sent to.
  Set<String> get sentTo => {
    for (var link in sync.links)
      if (link.direction == SyncDirection.outgoing) link.instance ?? '',
    for (var transfer in sync.transfers) transfer.instance,
  };

  /// Revokes the synchronization of the record with the partner instances the
  /// admin selects of [sentTo] and shows the result.
  Future<void> revokeSync() async {
    await revokeRecords(
      _context,
      recordIds: [record.recordId!],
      instances: sentTo,
    );
    await _reloadSync();
  }

  @override
  void dispose() {
    _events?.cancel();
    _transcript?.dispose();
    super.dispose();
  }

  Future<void> _reloadSync() async {
    try {
      sync = await _federationService.getRecordSync(record.recordId!);
      notifyListeners();
    } catch (_) {
      // The shown details are kept.
    }
  }

  void _updateProgress(FederationEvent event) {
    var progress = event.progress;
    if (progress == null || progress.recordId != record.recordId) {
      return;
    }

    sync = RecordSyncInfo(
      links: sync.links,
      problems: sync.problems,
      exclusions: sync.exclusions,
      transfers: [
        for (var transfer in sync.transfers)
          transfer.instance == progress.instance
              ? transfer.withProgress(progress.transferred, progress.size)
              : transfer,
      ],
    );
    notifyListeners();
  }

  /// Locks the record, so it can not be deleted.
  void lock() {
    record.locked = !(record.locked ?? false);
    notifyListeners();
  }
}

/// Number of artists, albums or genres suggested in the form.
const int _suggestionsTake = 50;

/// Number of languages of the records loaded for the form.
const int _languagesTake = 200;
