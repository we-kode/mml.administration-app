import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Remembers on this device, which raw files of a source folder are uploaded.
/// Every folder has its own file, so only the files of the shown folder are
/// in memory.
class ProcessedFilesService {
  static final ProcessedFilesService _instance =
      ProcessedFilesService.withFolder(
        () async => Directory(
          '${(await getApplicationSupportDirectory()).path}'
          '${Platform.pathSeparator}processed',
        ),
      );

  /// Number of remembered folders. The one not used for the longest time is
  /// forgotten first.
  static const int maxFolders = 20;

  final Future<Directory> Function() _storage;

  Future<void> _writing = Future.value();

  /// Creates a service, that stores its files in the folder [_storage]
  /// returns.
  @visibleForTesting
  ProcessedFilesService.withFolder(this._storage);

  /// Returns the singleton instance of the [ProcessedFilesService].
  static ProcessedFilesService getInstance() => _instance;

  /// Returns the versions of the uploaded files of the [folder] by their
  /// names. Unreadable data count as none.
  Future<Map<String, String>> load(String folder) async {
    try {
      await _writing;
      var data = jsonDecode(await (await _file(folder)).readAsString());
      return data['folder'] == folder
          ? Map<String, String>.from(data['files'])
          : {};
    } catch (_) {
      return {};
    }
  }

  /// Stores the versions of the uploaded [files] of the [folder] by their
  /// names. Without files the folder is forgotten.
  Future<void> save(String folder, Map<String, String> files) {
    var content = jsonEncode({'folder': folder, 'files': files});
    return _writing = _writing.then((_) async {
      try {
        var file = await _file(folder);
        if (files.isEmpty) {
          if (await file.exists()) {
            await file.delete();
          }
          return;
        }

        await file.parent.create(recursive: true);
        // An interrupted write keeps the previous data.
        var temporary = File('${file.path}.tmp');
        await temporary.writeAsString(content, flush: true);
        await temporary.rename(file.path);
        await _forgetOldest(file.parent);
      } on FileSystemException {
        // The files count as open in the next session.
      }
    });
  }

  Future<void> _forgetOldest(Directory storage) async {
    var files = [
      await for (var entity in storage.list())
        if (entity is File && entity.path.endsWith('.json'))
          (entity, (await entity.stat()).modified),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    for (var (file, _) in files.skip(maxFolders)) {
      await file.delete();
    }
  }

  /// Returns the file of the [folder], which contains the whole path, because
  /// different folders can rarely share a file.
  Future<File> _file(String folder) async {
    var name = folder.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
    var short = name.length > _maxName
        ? name.substring(name.length - _maxName)
        : name;
    return File(
      '${(await _storage()).path}${Platform.pathSeparator}'
      '${folder.length}_$short.json',
    );
  }
}

/// Longest part of the folder in the name of its file.
const int _maxName = 100;
