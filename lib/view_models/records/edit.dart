import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/tag_field.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/extensions/upload/upload_error.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/library/cover.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/services/library/library.dart';
import 'package:mml_admin/services/settings/record_settings.dart';
import 'package:mml_admin/types/records/record_validation_state.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';
import 'package:mml_admin/view_models/records/record_backup.dart';
import 'package:mml_admin/view_models/library/cover_actions.dart';
import 'package:mml_admin/models/ai/ai_suggestions.dart';
import 'package:mml_admin/models/federation/record_sync_info.dart';
import 'package:mml_admin/models/federation/sync_direction.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/records/record.dart';
import 'package:mml_admin/services/ai/ai.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/services/ai/ai_suggestion_exception.dart';
import 'package:mml_admin/services/federation/federation.dart';
import 'package:mml_admin/services/federation/federation_events.dart';
import 'package:mml_admin/services/groups/group.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/services/records/record.dart';
import 'package:mml_admin/view_models/common/backend_errors.dart';
import 'package:mml_admin/view_models/records/transcript.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/services/federation/sync.dart';
import 'package:mml_admin/view_models/federation/overview.dart';

/// View model for the edit record screen.
class RecordEditViewModel extends ChangeNotifier
    with DisposableNotifier, BackendErrors {
  final FederationService _federationService = FederationService.getInstance();
  final MessengerService _messengerService = MessengerService.getInstance();

  /// [Recordservice] used to load data for the record editing screen.
  final RecordService _service = RecordService.getInstance();

  final AiService _aiService;

  final CancelToken _suggestionToken = CancelToken();

  Timer? _suggestionsTimer;

  /// The values the AI can suggest for the record and its genre.
  AiSuggestions suggestions = const AiSuggestions();

  /// Whether the AI creates a title at the moment.
  bool suggestingTitle = false;

  /// Whether the AI detects the languages at the moment.
  bool suggestingLanguage = false;

  /// Controller of the title.
  final TextEditingController title = TextEditingController();

  /// Number of the languages set by the AI, by which the field knows, that it
  /// has to show other languages.
  int languageRevision = 0;

  /// Initializes the view model with the [aiService] to use.
  RecordEditViewModel({AiService? aiService})
    : _aiService = aiService ?? AiService.getInstance() {
    _aiService.status.addListener(notifyListeners);
  }

  /// Whether the server supports the AI.
  bool get supportsAi => _aiService.status.value != null;

  /// Whether the server has a library with covers to choose from.
  bool get hasLibrary => LibraryService.getInstance().supported.value;

  /// Loads the records similar to the one with the [recordId].
  Future<List<Record>> loadSimilar(String recordId) =>
      _aiService.similar(recordId);

  TranscriptViewModel? _transcript;

  /// Transcript of the record, which is saved with the record.
  TranscriptViewModel get transcript => _transcript ??= TranscriptViewModel(
    record.recordId!,
    service: _aiService,
    onProcessed: updateProcessed,
    onReloaded: () => reloads.value++,
  );

  /// Notifies after fields got new values from the server.
  final ValueNotifier<int> reloads = ValueNotifier(0);

  /// The title as stored on the server.
  String? _storedTitle;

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

  /// The rules of the metadata.
  RecordValidation validation = RecordValidation();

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
  bool get canSave => _canUpdateRecord || (backup?.canEdit ?? false);

  bool get _canUpdateRecord => canEditMetadata || canLock || canAssignGroups;

  /// Backup of the record, which is saved with the record, or null, if the
  /// server offers none.
  RecordBackupViewModel? backup;

  final PermissionService _permissions = PermissionService.getInstance();

  /// Returns whether the server supports the synchronization.
  bool get isSyncSupported => instance != null;

  /// The new cover chosen by the user or null, if the cover is not replaced.
  Uint8List? newCover;

  /// The cover chosen from the cover library or null.
  Cover? chosenCover;

  /// Whether the user removed the cover.
  bool coverRemoved = false;

  /// Returns whether the cover of the record can be changed.
  bool get canChangeCover => canEditMetadata && !record.isLegacy;

  /// Returns whether the record has a cover after saving.
  bool get hasCover =>
      newCover != null ||
      chosenCover != null ||
      (!coverRemoved && (record.cover?.isNotEmpty ?? false));

  /// Initialize the edit record view model.
  Future<bool> init(BuildContext context, String? recordId) async {
    _context = context;
    locales = AppLocalizations.of(context)!;
    return loadForm(context, () async {
      instance = await SyncService.getInstance().get();
      record = await _service.getRecord(recordId!);
      validation = await _loadValidation();
      if (BackupService.getInstance().status.value?.isSetUp ?? false) {
        backup ??= RecordBackupViewModel(
          recordId,
          onReloaded: () => reloads.value++,
        );
        await backup!.load();
      }
      _storedTitle = record.title;
      title.text = record.title ?? '';
      unawaited(loadSuggestions());
      if (canViewTranscript && (_aiService.status.value?.enabled ?? false)) {
        unawaited(transcript.watch());
      }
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

  /// Loads the validation of uploads. Without it only the title is required.
  Future<RecordValidation> _loadValidation() async {
    try {
      return await RecordSettingsService.getInstance().getValidationSettings();
    } catch (_) {
      return RecordValidation();
    }
  }

  /// Validates the given [title] and returns an error message or null if
  /// the [title] is valid.
  String? validateTitle(String? title) {
    return (record.title ?? '').isNotEmpty
        ? withBackendErrors(RecordValidationKeys.title, null)
        : locales.invalidTitle;
  }

  /// Returns the message of the error of the [value] of the property [key],
  /// see [RecordValidationKeys], or null, if it is valid. An error of the
  /// server is shown until the value changes. Values, which the admin cannot
  /// change, are not validated.
  String? validate(String key, String? value) {
    if (!canEditMetadata) {
      return null;
    }

    var error = validation.errorOf(key, value);
    return error != null
        ? locales.uploadError(error)
        : withBackendErrors(key, null);
  }

  /// Returns the [label] of the property [key] marked, if it is required.
  String label(String key, String label) =>
      validation[key] == RecordValidationState.required
      ? label.required
      : label;

  /// Whether the server stores changed track numbers.
  bool get canChangeTrackNumber =>
      canEditMetadata && LibraryService.getInstance().supported.value;

  /// Returns the error of the entered track number or null.
  String? validateTrackNumber(String? value) {
    var number = value?.trim() ?? '';
    return number.isNotEmpty &&
            (int.tryParse(number) ?? _maxTrack + 1) > _maxTrack
        ? locales.invalidTrackNumber
        : validate(RecordValidationKeys.number, number);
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
      if (_canUpdateRecord) {
        await _service.updateRecord(
          record,
          cover: newCover,
          coverId: chosenCover?.coverId,
          removeCover: coverRemoved,
        );
      }
      if (_transcript?.changed ?? false) {
        await _transcript!.save();
      }
      shouldClose = await backup?.save() ?? true;
      if (shouldClose) {
        // The form may stay open and then follows the state of the file.
        unawaited(backup?.load(saved: true));
      } else {
        // Shows the reason at the field of the path.
        formKey.currentState?.validate();
      }
    } on DioException catch (e) {
      var statusCode = e.response?.statusCode;

      if (statusCode == HttpStatus.badRequest) {
        _messengerService.showMessage(locales.invalidCover);
      } else if (statusCode == HttpStatus.unprocessableEntity) {
        _showErrors(e.response!.data);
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

  /// Shows the errors of the fields, which the server rejected.
  void _showErrors(dynamic data) {
    errors = {
      for (var entry in (data['errors'] as Map).entries)
        entry.key as String: [
          for (var code in entry.value) locales.uploadError(code as String),
        ],
    };
    formKey.currentState?.validate();
    notifyListeners();
  }

  /// Shows the title the processing created, unless the admin changed it, and
  /// the texts of the transcript.
  @visibleForTesting
  Future<void> updateProcessed() async {
    try {
      var stored = (await _service.getRecord(record.recordId!)).title;
      if (_suggestionToken.isCancelled) {
        return;
      }

      if (record.title == _storedTitle) {
        record.title = stored;
        title.text = stored ?? '';
      }
      _storedTitle = stored;
    } catch (_) {
      // The shown title is kept.
    }
    if (_suggestionToken.isCancelled) {
      return;
    }

    reloads.value++;
    notifyListeners();
    await loadSuggestions();
  }

  /// Loads which values the AI can suggest for the genre of the form.
  Future<void> loadSuggestions() async {
    if (!canEditMetadata || !(_aiService.status.value?.enabled ?? false)) {
      return;
    }

    var genre = record.genre;
    var loaded = await _aiService.suggestions(record.recordId!, genre);
    if (!_suggestionToken.isCancelled && genre == record.genre) {
      suggestions = loaded;
      notifyListeners();
    }
  }

  /// Changes the genre, by which the AI creates the title.
  void changeGenre(String value) {
    record.genre = value;
    _suggestionsTimer?.cancel();
    _suggestionsTimer = Timer(_suggestionsDelay, loadSuggestions);
  }

  /// Fills the title with a suggestion of the AI, unless the admin changes it
  /// meanwhile. Returns whether it was changed.
  Future<bool> suggestTitle() async {
    if (suggestingTitle) {
      return false;
    }

    var before = record.title;
    suggestingTitle = true;
    notifyListeners();
    var value = await _suggested(
      () => _aiService.suggestTitle(
        record.recordId!,
        record.genre,
        cancelToken: _suggestionToken,
      ),
      locales.aiNoTitleFound,
    );
    if (_suggestionToken.isCancelled) {
      return false;
    }

    suggestingTitle = false;
    var changed = value != null && record.title == before && value != before;
    if (changed) {
      record.title = value;
      title.text = value;
    }
    notifyListeners();
    return changed;
  }

  /// Fills the languages with those the AI detects, unless the admin changes
  /// them meanwhile. Returns whether they were changed.
  Future<bool> suggestLanguage() async {
    if (suggestingLanguage) {
      return false;
    }

    var before = record.language;
    suggestingLanguage = true;
    notifyListeners();
    var value = await _suggested(
      () => _aiService.suggestLanguage(
        record.recordId!,
        cancelToken: _suggestionToken,
      ),
      locales.aiNoLanguageFound,
    );
    if (_suggestionToken.isCancelled) {
      return false;
    }

    suggestingLanguage = false;
    var changed = value != null && record.language == before && value != before;
    if (changed) {
      record.language = value;
      languageRevision++;
    }
    notifyListeners();
    return changed;
  }

  /// Returns the suggested value. Without a value the [notFound] message or
  /// the error is shown.
  Future<String?> _suggested(
    Future<String?> Function() suggest,
    String notFound,
  ) async {
    try {
      var value = await suggest();
      if (value == null) {
        _messengerService.showMessage(notFound);
      }
      return value;
    } on AiSuggestionException catch (e) {
      _messengerService.showMessage(locales.aiSuggestionFailed(e.message));
    } on DioException catch (e) {
      if (!CancelToken.isCancel(e)) {
        _messengerService.showMessage(
          locales.aiSuggestionFailed(
            '${e.response?.statusCode ?? e.message ?? ''}',
          ),
        );
      }
    }
    return null;
  }

  /// Lets the user choose a JPEG or PNG image as new cover.
  Future<void> pickCover() async {
    var image = await CoverActions.pickImage(locales);
    if (image == null) {
      return;
    }

    clearBackendErrors(RecordValidationKeys.cover);
    newCover = image;
    chosenCover = null;
    coverRemoved = false;
    notifyListeners();
  }

  /// Uses the [cover] of the cover library.
  void chooseCover(Cover cover) {
    clearBackendErrors(RecordValidationKeys.cover);
    chosenCover = cover;
    newCover = null;
    coverRemoved = false;
    notifyListeners();
  }

  /// Removes the cover of the record when saving.
  Future<void> removeCover() async {
    clearBackendErrors(RecordValidationKeys.cover);
    newCover = null;
    chosenCover = null;
    coverRemoved = true;
    notifyListeners();
  }

  /// Returns the artists of the records, whose names contain the [text].
  Future<ModelList> getArtists(String text) =>
      _service.getArtists(text, 0, suggestionsTake);

  /// Returns the albums of the records, whose names contain the [text].
  Future<ModelList> getAlbums(String text) =>
      _service.getAlbums(text, 0, suggestionsTake);

  /// Returns the genres of the records, whose names contain the [text].
  Future<ModelList> getGenres(String text) =>
      _service.getGenres(text, 0, suggestionsTake);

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
    _aiService.status.removeListener(notifyListeners);
    _suggestionsTimer?.cancel();
    _suggestionToken.cancel();
    title.dispose();
    reloads.dispose();
    _events?.cancel();
    _transcript?.dispose();
    backup?.dispose();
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

/// Time without typing a genre, after which the suggestions are loaded.
const Duration _suggestionsDelay = Duration(milliseconds: 400);

/// Largest track number.
const int _maxTrack = 2147483647;

/// Number of languages of the records loaded for the form.
const int _languagesTake = 200;
