import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/vertical_spacer.dart';
import 'package:mml_admin/extensions/permission_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/roles/edit.dart';
import 'package:provider/provider.dart';

/// View of the create/edit dialog for admin roles.
class RoleEditDialog extends StatelessWidget {
  /// Id of the role to edit or null if a new role should be created.
  final int? roleId;

  /// View model used instead of a new one in tests.
  final RoleEditDialogViewModel? viewModel;

  /// Initializes the view for the role create/edit dialog.
  const RoleEditDialog({super.key, required this.roleId, this.viewModel});

  /// Builds the role create/edit dialog.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RoleEditDialogViewModel>(
      create: (context) => viewModel ?? RoleEditDialogViewModel(),
      builder: (context, _) {
        var vm = Provider.of<RoleEditDialogViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;

        return AlertDialog(
          title: Text(roleId != null ? locales.editRole : locales.createRole),
          content: FutureBuilder(
            future: vm.init(context, roleId),
            builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
              if (!snapshot.hasData) {
                return const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [CircularProgressIndicator()],
                );
              }

              return snapshot.data! ? _createEditForm(context) : Container();
            },
          ),
          actions: _createActions(context, vm),
        );
      },
    );
  }

  Widget _createEditForm(BuildContext context) {
    return Consumer<RoleEditDialogViewModel>(
      builder: (context, vm, _) {
        var editable = vm.isEditable;
        return SizedBox(
          width: 520,
          child: Form(
            key: vm.formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  enabled: editable,
                  maxLength: vm.maxNameLength,
                  initialValue: vm.role.name,
                  decoration: InputDecoration(
                    labelText: vm.locales.roleName,
                    errorMaxLines: 5,
                  ),
                  onChanged: (String? name) {
                    vm.clearBackendErrors();
                    vm.role.name = name;
                  },
                  onSaved: (String? name) => vm.role.name = name?.trim(),
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: vm.validateName,
                ),
                verticalSpacer,
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(vm.locales.fullAccess),
                  subtitle: Text(vm.locales.fullAccessHint),
                  value: vm.role.isFullAccess,
                  onChanged: editable && vm.canGrantFullAccess
                      ? vm.setFullAccess
                      : null,
                ),
                if (!vm.role.isFullAccess)
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          for (var area in vm.catalog.keys)
                            _area(vm, area, editable),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _area(RoleEditDialogViewModel vm, String area, bool editable) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      leading: Checkbox(
        tristate: true,
        value: vm.areaState(area),
        onChanged: editable
            ? (_) => vm.setArea(area, vm.areaState(area) != true)
            : null,
      ),
      title: Row(
        children: [
          Icon(PermissionLabels.areaIcon(area), size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(vm.locales.permissionArea(area))),
        ],
      ),
      children: [
        for (var permission in vm.catalog[area]!)
          CheckboxListTile(
            contentPadding: const EdgeInsets.only(left: 40),
            title: Text(vm.locales.permissionAction(permission)),
            subtitle: vm.foreignRequirements(permission).isEmpty
                ? null
                : Text(
                    vm.locales.permissionRequires(
                      vm
                          .foreignRequirements(permission)
                          .map(vm.locales.permissionName)
                          .join(', '),
                    ),
                  ),
            value: vm.role.permissions.contains(permission),
            onChanged: editable
                ? (granted) => vm.setPermission(permission, granted ?? false)
                : null,
          ),
      ],
    );
  }

  List<Widget> _createActions(
    BuildContext context,
    RoleEditDialogViewModel vm,
  ) {
    var locales = AppLocalizations.of(context)!;

    return [
      Consumer<RoleEditDialogViewModel>(
        builder: (context, value, child) {
          return TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              value.roleLoadedSuccessfully && !value.isEditable
                  ? locales.close
                  : locales.cancel,
            ),
          );
        },
      ),
      Consumer<RoleEditDialogViewModel>(
        builder: (context, value, child) {
          return value.roleLoadedSuccessfully && !value.isEditable
              ? const SizedBox.shrink()
              : TextButton(
                  onPressed: value.roleLoadedSuccessfully ? vm.saveRole : null,
                  child: Text(locales.save),
                );
        },
      ),
    ];
  }
}
