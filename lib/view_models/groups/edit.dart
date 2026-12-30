import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/groups/group.dart';
import 'package:mml_admin/view_models/common/backend_errors.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// View model for the group edit and create dialog.
class GroupEditDialogViewModel extends ChangeNotifier
    with DisposableNotifier, BackendErrors {
  /// [GroupService] used to load data for the group edit and create dialog.
  final GroupService _groupService = GroupService.getInstance();

  /// Key of the group edit form.
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// Current build context.
  late BuildContext _context;

  /// The group to be created or edited.
  late Group group;

  /// Locales of the application.
  late AppLocalizations locales;

  /// Flag that indicates whether the group is successful loaded.
  bool groupLoadedSuccessfully = false;

  /// Name of the group name field in the errors response.
  final String nameField = 'Name';

  /// Name of the is default flag field in the errors response.
  final String isDefaultField = 'IsDefault';

  /// Initializes the ViewModel and loads the group with the given [groupId] or
  /// creates an new group model if the id is not passed.
  Future<bool> init(BuildContext context, String? groupId) async {
    locales = AppLocalizations.of(context)!;
    _context = context;

    return loadForm(context, () async {
      group = groupId == null ? Group() : await _groupService.getGroup(groupId);
      groupLoadedSuccessfully = true;
      notifyListeners();
    });
  }

  /// Validates the given [groupName] and returns an error message or null if
  /// the [groupName] is valid.
  String? validateGroupName(String? groupName) {
    var error = (groupName ?? '').isNotEmpty ? null : locales.invalidGroupName;

    return withBackendErrors(nameField, error);
  }

  /// Validates the given [isDefault] flag and returns an error message or null
  /// if the [isDefault] flag is valid.
  String? validateIsDefault(bool? isDefault) {
    var error = isDefault == null ? locales.invalidGroupIsDefault : null;

    return withBackendErrors(isDefaultField, error);
  }

  /// Saves (creates or updates) the group and closes the group dialog on
  /// success.
  Future<void> saveGroup() async {
    var nav = Navigator.of(_context);
    if (groupLoadedSuccessfully &&
        await saveForm(
          formKey,
          () => group.id != null
              ? _groupService.updateGroup(group)
              : _groupService.createGroup(group),
        )) {
      nav.pop(true);
    }
  }
}
