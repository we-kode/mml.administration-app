import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/extensions/common/file_name.dart';
import 'package:mml_admin/extensions/library/library_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/manager/image_cache_manager.dart';
import 'package:mml_admin/models/library/cover.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/library/covers.dart';
import 'package:mml_admin/view_models/records/overview.dart';

/// Actions on covers of the cover library.
abstract final class CoverActions {
  /// Lets the admin pick a JPEG or PNG image. Returns its content or null.
  static Future<Uint8List?> pickImage(AppLocalizations locales) async {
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
    return file?.readAsBytes();
  }

  /// Lets the admin save the image of the [cover] as file, or the new [image],
  /// which is not saved in the cover yet.
  static Future<void> download(
    AppLocalizations locales,
    Cover cover, {
    Uint8List? image,
  }) async {
    var messenger = MessengerService.getInstance();
    try {
      var content = image ?? await load(cover.fileName);
      var location = await RecordsViewModel.pick(
        () => getSaveLocation(suggestedName: fileName(locales, cover, content)),
      );
      if (location == null) {
        return;
      }

      await XFile.fromData(content).saveTo(location.path);
      messenger.showMessage(locales.coversDownloaded(1));
    } on DioException {
      // Errors are shown by the api service.
    } on FileSystemException catch (e) {
      messenger.showMessage(messenger.unexpectedError(e.message));
    }
  }

  /// Lets the admin save the images of the [covers], several ones in a folder.
  static Future<void> downloadAll(
    AppLocalizations locales,
    List<Cover> covers,
  ) async {
    if (covers.length == 1) {
      return download(locales, covers.single);
    }

    var folder = await RecordsViewModel.pick(
      () => getDirectoryPath(confirmButtonText: locales.download),
    );
    if (folder == null) {
      return;
    }

    var messenger = MessengerService.getInstance();
    var saved = 0;
    try {
      await withProgress(() async {
        for (var cover in covers) {
          await saveIn(folder, locales, cover, await load(cover.fileName));
          saved++;
        }
      });
    } on DioException {
      // Errors are shown by the api service.
    } on FileSystemException catch (e) {
      messenger.showMessage(messenger.unexpectedError(e.message));
      return;
    }

    if (saved > 0) {
      messenger.showMessage(locales.coversDownloaded(saved));
    }
  }

  /// Saves the [content] of the [cover] in the [folder] without replacing an
  /// existing file.
  @visibleForTesting
  static Future<void> saveIn(
    String folder,
    AppLocalizations locales,
    Cover cover,
    Uint8List content,
  ) async {
    var name = fileName(locales, cover, content);
    var dot = name.lastIndexOf('.');
    var file = File('$folder${Platform.pathSeparator}$name');
    for (var i = 2; file.existsSync(); i++) {
      file = File(
        '$folder${Platform.pathSeparator}'
        '${name.substring(0, dot)} ($i)${name.substring(dot)}',
      );
    }
    await file.writeAsBytes(content);
  }

  /// Loads the image stored in the file with the [fileName] on the server.
  @visibleForTesting
  static Future<Uint8List> load(String fileName) async =>
      (await ImageCacheManager().getSingleFile(fileName)).readAsBytes();

  /// Returns the suggested name of the file for the [content] of the [cover].
  /// The server names all files as JPEG images, so the type is taken from the
  /// content.
  @visibleForTesting
  static String fileName(
    AppLocalizations locales,
    Cover cover,
    Uint8List content,
  ) {
    var name = locales.coverName(cover).toFileName();
    var isPng = content.isNotEmpty && content.first == 0x89;
    return '${name.length > _maxFileName ? name.substring(0, _maxFileName) : name}.${isPng ? 'png' : 'jpg'}';
  }

  /// Deletes the covers with the [ids] after the admin confirmed it. Returns
  /// whether the covers have to be loaded again.
  static Future<bool> delete(
    BuildContext context,
    List<String> ids, {
    CoverService? service,
  }) async {
    var locales = AppLocalizations.of(context)!;
    if (ids.isEmpty || !await showDeleteDialog(context)) {
      return false;
    }

    try {
      var used = await withProgress(
        () => (service ?? CoverService.getInstance()).delete(ids),
      );
      if (used.isNotEmpty) {
        MessengerService.getInstance().showMessage(
          '${locales.coverName(used.first)}: '
          '${locales.stillUsed(locales.coverUsage(used.first))}',
        );
      }
      return true;
    } catch (_) {
      // Errors are shown by the api service.
      return false;
    }
  }

  /// Uploads the images of the [paths], named by their files, and shows how
  /// many were added. Images, which exist already or are no JPEG or PNG
  /// images, are skipped.
  static Future<void> upload(
    AppLocalizations locales,
    List<String> paths, {
    CoverService? service,
  }) async {
    var (added, skipped) = (0, 0);
    for (var path in paths) {
      try {
        var name = path.split(RegExp(r'[\\/]')).last;
        var existing = await (service ?? CoverService.getInstance()).save(
          Cover(name: name.replaceFirst(RegExp(r'\.[^.]*$'), '')),
          image: await File(path).readAsBytes(),
        );
        existing == null ? added++ : skipped++;
      } on DioException catch (e) {
        if (e.response?.statusCode != HttpStatus.badRequest) {
          // Errors are shown by the api service.
          break;
        }
        skipped++;
      } on FileSystemException {
        skipped++;
      }
    }

    if (added + skipped > 0) {
      MessengerService.getInstance().showMessage(
        [
          if (added > 0) locales.coversUploaded(added),
          if (skipped > 0) locales.coversSkipped(skipped),
        ].join(' · '),
      );
    }
  }
}

/// Longest suggested name of a file, which all file systems support.
const int _maxFileName = 100;
