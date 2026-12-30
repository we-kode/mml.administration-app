import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/common/router.dart';
import 'package:mml_admin/services/groups/group.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/services/upload/upload.dart';
import 'package:mml_admin/services/upload/upload_formats.dart';
import 'package:mml_admin/types/roles/permissions.dart';

/// ViewModel of the form, which selects the groups of records to upload.
class RecordsUploadDialogViewModel extends ChangeNotifier {
  final PermissionService _permissions = PermissionService.getInstance();

  /// Whether groups can be assigned.
  bool get canAssignGroups =>
      _permissions.can([Permissions.recordsAssignGroups]);

  /// [GroupService] used to load the groups.
  final GroupService _groupService;

  /// [UploadService] which uploads the records.
  final UploadService _uploadService;

  /// Initializes the view model. A custom [groupService] and [uploadService]
  /// can be passed for tests.
  RecordsUploadDialogViewModel({
    GroupService? groupService,
    UploadService? uploadService,
  }) : _groupService = groupService ?? GroupService.getInstance(),
       _uploadService = uploadService ?? UploadService.getInstance();

  /// Groups to which the uploaded records will be added.
  List<Group> selectedGroups = [];

  /// All groups.
  List<Group> groups = [];

  Future<bool>? _loading;

  /// Loads the groups once, see [init].
  Future<bool> load() => _loading ??= init();

  /// Loads the groups and selects the default groups.
  Future<bool> init() async {
    groups = (await getGroups()).whereType<Group>().toList();
    selectedGroups = groups.where((group) => group.isDefault).toList();
    return true;
  }

  /// Loads all groups from the server.
  Future<ModelList> getGroups() async {
    return await _groupService.getGroups(null, 0, -1);
  }

  /// Returns the folders and audio files of the [paths]. The other files are
  /// skipped with a message.
  static List<String> accept(List<String> paths) {
    var formats = UploadFormatsService.getInstance();
    var accepted = <String>[];
    var skipped = <String>[];
    for (var path in paths) {
      (FileSystemEntity.isDirectorySync(path) || formats.accepts(path)
              ? accepted
              : skipped)
          .add(path);
    }

    if (skipped.isNotEmpty) {
      var context = RouterService.getInstance().navigatorKey.currentContext!;
      MessengerService.getInstance().showMessage(
        AppLocalizations.of(context)!.uploadUnsupported(
          skipped.map((path) => path.split(RegExp(r'[\\/]')).last).join(', '),
        ),
      );
    }

    return accepted;
  }

  /// Adds the audio files of the [paths] with the selected groups to the
  /// upload queue.
  Future<void> upload(List<String> paths) => _uploadService.add(
    paths,
    selectedGroups.map((group) => group.id!).toList(),
  );
}
