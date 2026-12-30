import 'dart:io';
import 'dart:isolate';

import 'package:mml_admin/models/upload/tagging_file.dart';

/// Finds the audio files of a source folder.
abstract final class RawFileScanner {
  /// Returns the files of the [folder] and its subfolders with one of the
  /// [extensions], sorted by their names, and whether all subfolders could be
  /// read. Throws a [FileSystemException], if the folder cannot be read.
  ///
  /// Folders can contain many files, so they are read in the background.
  static Future<(List<TaggingFile>, bool)> scan(
    String folder,
    List<String> extensions,
  ) => Isolate.run(() => _scan(folder, extensions));

  static (List<TaggingFile>, bool) _scan(
    String folder,
    List<String> extensions,
  ) {
    var found = <(String, TaggingFile)>[];
    var complete = true;
    var prefix = folder.endsWith(Platform.pathSeparator)
        ? folder.length
        : folder.length + 1;

    void visit(Directory directory) {
      for (var entity in directory.listSync(followLinks: false)) {
        if (entity is Directory) {
          try {
            visit(entity);
          } on FileSystemException {
            // A subfolder without access does not hide the other files.
            complete = false;
          }
          continue;
        }

        var dot = entity.path.lastIndexOf('.');
        if (entity is! File ||
            !extensions.contains(
              entity.path.substring(dot + 1).toLowerCase(),
            )) {
          continue;
        }

        var stat = entity.statSync();
        if (stat.type != FileSystemEntityType.notFound) {
          var name = entity.path.substring(prefix);
          found.add((
            _sortKey(name),
            TaggingFile(
              path: entity.path,
              name: name,
              size: stat.size,
              modified: stat.modified,
            ),
          ));
        }
      }
    }

    visit(Directory(folder));
    found.sort((a, b) => a.$1.compareTo(b.$1));
    return ([for (var (_, file) in found) file], complete);
  }

  /// Sorts numbers in names by their value, so 10 follows 9.
  static String _sortKey(String name) => name.toLowerCase().replaceAllMapped(
    RegExp(r'\d+'),
    (match) => match[0]!.padLeft(12, '0'),
  );
}
