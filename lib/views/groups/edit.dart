import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/save_and_close.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/view_models/groups/edit.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// Form to create or edit a group, shown in a side sheet.
class GroupEditDialog extends StatelessWidget {
  /// Id of the group to edit or null if a new group should be created.
  final String? groupId;

  /// Initializes the view for the group create/edit dialog.
  const GroupEditDialog({super.key, required this.groupId});

  /// Builds the group form.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<GroupEditDialogViewModel>(
      create: (context) => GroupEditDialogViewModel(),
      builder: (context, _) {
        var vm = Provider.of<GroupEditDialogViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;

        return Consumer<GroupEditDialogViewModel>(
          builder: (context, value, content) => FormPane(
            title: groupId != null ? locales.editGroup : locales.createGroup,
            onClose: value.groupLoadedSuccessfully
                ? () => Navigator.pop(context, false)
                : null,
            onSave: value.groupLoadedSuccessfully
                ? () => saveAndClose(context, vm.saveGroup)
                : null,
            child: content!,
          ),
          child: AsyncContent<bool>(
            load: () => vm.init(context, groupId),
            builder: (context, result) {
              return result ? _createEditForm(context, vm) : Container();
            },
          ),
        );
      },
    );
  }

  /// Creates the edit form.
  Widget _createEditForm(BuildContext context, GroupEditDialogViewModel vm) {
    return Form(
      key: vm.formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            onFieldSubmitted: (_) => saveAndClose(context, vm.saveGroup),
            initialValue: vm.group.name,
            decoration: InputDecoration(
              labelText: vm.locales.groupName.required,
            ),
            onChanged: (String? name) {
              vm.clearBackendErrors(vm.nameField);
              vm.group.name = name;
            },
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: vm.validateGroupName,
          ),
          verticalSpacer,
          FormField(
            initialValue: vm.group.isDefault,
            builder: (FormFieldState<bool> state) {
              return InputDecorator(
                decoration: InputDecoration(errorText: state.errorText),
                child: WkdSwitchTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    vm.locales.groupIsDefault,
                    style: state.isValid
                        ? null
                        : TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                  subtitle: Text(
                    vm.locales.groupIsDefaultHint,
                    style: state.isValid
                        ? null
                        : TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                  value: state.value ?? false,
                  onChanged: (bool? isDefault) {
                    state.didChange(isDefault);
                    vm.clearBackendErrors(vm.isDefaultField);
                    vm.group.isDefault = isDefault ?? false;
                  },
                ),
              );
            },
            onSaved: (bool? isDefault) {
              vm.clearBackendErrors(vm.isDefaultField);
              vm.group.isDefault = isDefault ?? false;
            },
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: vm.validateIsDefault,
          ),
        ],
      ),
    );
  }
}
