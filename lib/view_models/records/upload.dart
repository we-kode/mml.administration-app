import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/group.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/services/group.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/services/upload.dart';
import 'package:mml_admin/types/permissions.dart';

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

  /// Adds the audio files of the [paths] with the selected groups to the
  /// upload queue.
  Future<void> upload(List<String> paths) => _uploadService.add(
    paths,
    selectedGroups.map((group) => group.id!).toList(),
  );
}
