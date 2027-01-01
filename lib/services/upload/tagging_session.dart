import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/backup/upload_backup.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/models/upload/tagging_draft.dart';
import 'package:mml_admin/models/upload/tagging_file.dart';
import 'package:mml_admin/models/upload/upload_item.dart';
import 'package:mml_admin/models/upload/upload_tags.dart';
import 'package:mml_admin/services/upload/processed_files.dart';
import 'package:mml_admin/services/upload/raw_file_scanner.dart';
import 'package:mml_admin/services/upload/upload.dart';
import 'package:mml_admin/services/upload/upload_formats.dart';
import 'package:mml_admin/types/upload/tagging_state.dart';
import 'package:mml_admin/types/upload/upload_state.dart';

/// Session, in which an admin tags the raw files of a folder one after
/// another. Saved files are uploaded at once in the background.
class TaggingSession extends ChangeNotifier {
  /// The source folder.
  final String folder;

  /// Ids of the groups of all records of the session.
  final List<String> groups;

  /// Day of all records or null, if the records have the day of their file.
  final DateTime? date;

  /// Requests the backup of all records or null.
  final UploadBackup? backup;

  /// The rules of the metadata.
  final RecordValidation validation;

  /// Keys of the [RecordValidationKeys], whose values are kept for the
  /// following files.
  final Set<String> kept = {};

  final UploadService _uploads;
  final UploadFormatsService _formats;
  final ProcessedFilesService _processed;

  /// The files of the folder sorted by their names.
  List<TaggingFile> files = [];

  /// Whether the folder is read at the moment.
  bool loading = false;

  /// Whether the folder could not be read.
  bool failed = false;

  /// The file shown in the form or null, if it is closed.
  final ValueNotifier<TaggingFile?> selected = ValueNotifier(null);

  /// Entered values, which are not saved yet. They apply to the file selected
  /// next.
  TaggingDraft? unsaved;

  /// The values of the last newly saved file.
  TaggingDraft? _last;

  /// Initializes the session. Its files are read with [refresh].
  TaggingSession({
    required this.folder,
    required this.groups,
    required this.validation,
    this.date,
    this.backup,
    UploadService? uploads,
    UploadFormatsService? formats,
    ProcessedFilesService? processed,
  }) : _uploads = uploads ?? UploadService.getInstance(),
       _formats = formats ?? UploadFormatsService.getInstance(),
       _processed = processed ?? ProcessedFilesService.getInstance();

  /// Number of files, which are part of the library.
  int get done => files.where((file) => file.state == TaggingState.done).length;

  /// Reads the files of the folder. Files saved in this session keep their
  /// state, and uploaded files, which were deleted, are forgotten.
  Future<void> refresh() async {
    if (loading) {
      return;
    }

    loading = true;
    notifyListeners();
    try {
      var versions = await _processed.load(folder);
      var known = {for (var file in files) file.name: file};
      var (found, complete) = await RawFileScanner.scan(
        folder,
        _formats.extensions.value,
      );
      files = [
        for (var file in found)
          if (known[file.name] case var previous?
              when previous.version == file.version)
            previous
          else
            file..processed = versions[file.name] == file.version,
      ];
      failed = false;
      // Files of subfolders, which cannot be read, are not forgotten.
      if (complete && versions.length != _versions().length) {
        await _processed.save(folder, _versions());
      }
    } on FileSystemException {
      failed = true;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Returns the values shown first for the [file]: the saved ones or those
  /// taken over from the last file.
  TaggingDraft draftOf(TaggingFile file) {
    if (file.saved != null) {
      return file.saved!.copy();
    }

    var last = _last;
    if (last == null) {
      return TaggingDraft();
    }

    String? keep(String key, String? value) =>
        kept.contains(key) ? value : null;
    return TaggingDraft(
      trackNumber: (last.trackNumber ?? 0) + 1,
      title: keep(RecordValidationKeys.title, last.title),
      artist: keep(RecordValidationKeys.artist, last.artist),
      genre: keep(RecordValidationKeys.genre, last.genre),
      language: keep(RecordValidationKeys.language, last.language),
      album: last.album,
      cover: last.cover,
    );
  }

  /// Uploads the [file] with the values of the [draft] in the background.
  /// Returns false, if the file is missing or changed since it was read, e.g.
  /// because it is still recorded. A changed file can be saved again.
  Future<bool> save(TaggingFile file, TaggingDraft draft) async {
    var stat = await File(file.path).stat();
    if (stat.type == FileSystemEntityType.notFound) {
      return false;
    }

    if (stat.size != file.size || stat.modified != file.modified) {
      file
        ..size = stat.size
        ..modified = stat.modified;
      return false;
    }

    // A repeated upload does not change the counting.
    if (file.saved?.trackNumber != draft.trackNumber) {
      _last = draft.copy();
    }
    file.saved = draft.copy();
    file.processed = false;
    var item = file.upload = UploadItem(
      file.path,
      groups,
      tags: UploadTags(
        title: _text(draft.title),
        artist: _text(draft.artist),
        album: _text(draft.album),
        genre: _text(draft.genre),
        language: _text(draft.language),
        trackNumber: draft.trackNumber ?? 0,
        date: date ?? file.modified,
        coverId: draft.cover?.coverId,
        image: draft.cover?.image,
      ),
      backup: backup,
      onFinished: (item) => _onFinished(file, item),
    );
    unawaited(_uploads.addItem(item));
    notifyListeners();
    return true;
  }

  /// Returns the next open file after the [file] or, after the last one, the
  /// first open file; null, if no file is open.
  TaggingFile? nextOpen(TaggingFile file) {
    var index = files.indexOf(file) + 1;
    return files
        .skip(index)
        .followedBy(files.take(index))
        .where((other) => other.state == TaggingState.open)
        .firstOrNull;
  }

  /// Marks the processed [files] as open, so they can be uploaded again, e.g.
  /// after their records were deleted. Values saved in this session are shown
  /// again.
  void reopen(Iterable<TaggingFile> files) {
    for (var file in files.where((file) => file.state == TaggingState.done)) {
      file
        ..processed = false
        ..upload = null;
    }
    unawaited(_processed.save(folder, _versions()));
    notifyListeners();
  }

  /// Keeps the value of the property [key] for the following files or stops
  /// keeping it.
  void toggleKept(String key) {
    kept.contains(key) ? kept.remove(key) : kept.add(key);
    notifyListeners();
  }

  void _onFinished(TaggingFile file, UploadItem item) {
    if (item.state == UploadState.done || TaggingFile.isKnown(item)) {
      file.processed = true;
      unawaited(_processed.save(folder, _versions()));
    }
    notifyListeners();
  }

  Map<String, String> _versions() => {
    for (var file in files)
      if (file.processed) file.name: file.version,
  };

  static String? _text(String? value) {
    var text = value?.trim() ?? '';
    return text.isEmpty ? null : text;
  }
}
