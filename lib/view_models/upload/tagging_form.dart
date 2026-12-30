import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/extensions/upload/upload_error.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/models/upload/tagging_cover.dart';
import 'package:mml_admin/models/upload/tagging_draft.dart';
import 'package:mml_admin/models/upload/tagging_file.dart';
import 'package:mml_admin/models/upload/upload_defaults.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/player/record_player.dart';
import 'package:mml_admin/services/records/record.dart';
import 'package:mml_admin/services/upload/tagging_session.dart';
import 'package:mml_admin/types/records/record_validation_state.dart';

/// View model of the form, in which the admin enters the metadata of one raw
/// file of a tagging session.
class TaggingFormViewModel extends ChangeNotifier {
  /// The session of the file.
  final TaggingSession session;

  TaggingFile _file;

  /// The file, to which the values apply.
  TaggingFile get file => _file;

  /// Values of the form.
  final TaggingDraft draft;

  /// Values the form suggested for the file.
  final TaggingDraft _initial;

  /// Notifies after the server told, which values it adds.
  final ValueNotifier<int> reloads = ValueNotifier(0);

  final RecordService _service;

  /// The values the server adds, if they are missing.
  UploadDefaults defaults = const UploadDefaults();

  Timer? _timer;
  int _request = 0;
  bool _disposed = false;

  /// Initializes the form of the [file] and asks for the values the server
  /// adds.
  TaggingFormViewModel(this.session, TaggingFile file, {RecordService? service})
    : _file = file,
      draft = session.unsaved?.copy() ?? session.draftOf(file),
      _initial = session.draftOf(file),
      _service = service ?? RecordService.getInstance() {
    session.unsaved = null;
    unawaited(_loadDefaults());
  }

  /// The chosen cover or the one of the cover library matching the values.
  TaggingCover? get cover =>
      draft.cover ??
      (defaults.coverId == null
          ? null
          : TaggingCover.library(defaults.coverId, defaults.coverFileName));

  /// Whether the cover is not chosen, but matches the values.
  bool get isCoverMatched => draft.cover == null && cover != null;

  /// Whether the admin entered values, which are not saved.
  bool get changed => !draft.sameAs(_initial);

  /// Id, under which the file is played like a record.
  String get playerId => RecordPlayerService.fileId(_file.path);

  /// Stops the player, if it plays the file.
  void stopPlayer() {
    var player = RecordPlayerService.getInstance();
    if (player.current.value == playerId) {
      unawaited(player.stop());
    }
  }

  /// Shows the [message] to the admin.
  void showMessage(String message) =>
      MessengerService.getInstance().showMessage(message);

  /// Applies the entered values to another [file].
  void changeFile(TaggingFile file) {
    _file = file;
    notifyListeners();
  }

  /// Uses the [cover], the matching one with null.
  void changeCover(TaggingCover? cover) {
    draft.cover = cover;
    notifyListeners();
  }

  /// Changes one of the values, by which the server finds the cover and
  /// decides whether it creates the title.
  void changeMatched(void Function() change) {
    change();
    _timer?.cancel();
    _timer = Timer(_defaultsDelay, _loadDefaults);
  }

  /// Keeps the value of the property [key] for the following files or stops
  /// keeping it.
  void toggleKept(String key) {
    session.toggleKept(key);
    notifyListeners();
  }

  /// Returns the message of the error of the [value] of the property [key] or
  /// null, if it is valid or added by the server.
  String? validate(AppLocalizations locales, String key, String? value) {
    var error = session.validation.errorOf(key, value);
    var added =
        (error == RecordValidationErrors.title && defaults.title) ||
        (error == RecordValidationErrors.cover && cover != null);
    return error == null || added ? null : locales.uploadError(error);
  }

  /// Returns the error of the entered track number or null.
  String? validateTrack(AppLocalizations locales, String? value) {
    var number = int.tryParse(value?.trim() ?? '') ?? 0;
    return number < 1 || number > _maxTrack
        ? locales.taggingTrackMissing
        : null;
  }

  /// Returns the [label] of the property [key] marked, if it is required.
  String label(String key, String label) =>
      session.validation[key] == RecordValidationState.required
      ? label.required
      : label;

  /// Uploads the file in the background. Returns false, if it changed since it
  /// was read. The matching cover then stays for the session.
  Future<bool> save() => session.save(file, draft.copy()..cover = cover);

  /// Returns the artists of the records, whose names contain the [text].
  Future<ModelList> getArtists(String text) =>
      _service.getArtists(text, 0, _take);

  /// Returns the albums of the records, whose names contain the [text].
  Future<ModelList> getAlbums(String text) =>
      _service.getAlbums(text, 0, _take);

  /// Returns the genres of the records, whose names contain the [text].
  Future<ModelList> getGenres(String text) =>
      _service.getGenres(text, 0, _take);

  /// Returns the languages of the records.
  Future<ModelList> getLanguages() =>
      _service.getLanguages(null, 0, _languagesTake);

  Future<void> _loadDefaults() async {
    var request = ++_request;
    try {
      var loaded = await _service.uploadDefaults(
        draft.genre,
        draft.artist,
        draft.album,
      );
      if (_disposed || request != _request) {
        return;
      }

      defaults = loaded;
      notifyListeners();
      reloads.value++;
    } catch (_) {
      // Errors are shown by the api service. The server checks the values.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    reloads.dispose();
    super.dispose();
  }
}

/// Time without typing, after which the server is asked.
const Duration _defaultsDelay = Duration(milliseconds: 400);

/// Largest track number.
const int _maxTrack = 2147483647;

/// Number of known values suggested in a field.
const int _take = 50;

/// Number of languages of the records loaded for the form.
const int _languagesTake = 200;
