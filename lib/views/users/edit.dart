import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/save_and_close.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/wkd_password_field.dart';
import 'package:mml_admin/components/lists/selection_checklist.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/models/roles/role.dart';
import 'package:mml_admin/view_models/users/edit.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// View of the create/edit dialog for users.
class UsersEditDialog extends StatelessWidget {
  /// Id of the user to edit or null if a new user should be created.
  final int? userId;

  /// View model of the dialog, a new one by default.
  final UsersEditDialogViewModel? viewModel;

  /// Initializes the view for the user create/edit dialog.
  const UsersEditDialog({
    super.key,
    required this.userId,
    @visibleForTesting this.viewModel,
  });

  /// Builds the user create/edit dialog.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<UsersEditDialogViewModel>(
      create: (context) => viewModel ?? UsersEditDialogViewModel(),
      builder: (context, _) {
        var vm = Provider.of<UsersEditDialogViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;

        var title = userId != null ? locales.editUser : locales.createUser;
        return AsyncContent<bool>(
          load: () => vm.init(context, userId),
          frame: (context, state) => FormPane(title: title, child: state),
          builder: (context, loaded) {
            if (!loaded) {
              return FormPane(title: title, child: const SizedBox.shrink());
            }

            return Form(
              key: vm.formKey,
              child: FormPane(
                title: title,
                onClose: () => Navigator.pop(context, false),
                onSave: vm.canSave
                    ? () => saveAndClose(context, vm.saveUser)
                    : null,
                tabs: [
                  (Tab(text: locales.general), _createEditForm(context, vm)),
                  if (vm.rolesSupported)
                    (
                      Tab(text: locales.roles),
                      SelectionChecklist(
                        load: vm.getRoles,
                        selected: vm.user.roles ?? [],
                        editable: vm.canAssignRoles,
                        onChanged: (items) => vm.setRoles(items.cast<Role>()),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Creates the name and password of the admin.
  Widget _createEditForm(BuildContext context, UsersEditDialogViewModel vm) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          onFieldSubmitted: (_) => saveAndClose(context, vm.saveUser),
          initialValue: vm.user.name,
          enabled: vm.canEditUser,
          decoration: InputDecoration(labelText: vm.locales.username.required),
          onChanged: (String? name) {
            vm.clearBackendErrors(vm.nameField);
            vm.user.name = name;
          },
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: vm.validateUsername,
        ),
        if (vm.entersPassword) ...[
          verticalSpacer,
          Consumer<UsersEditDialogViewModel>(
            builder: (context, value, child) {
              return WkdPasswordField(
                onFieldSubmitted: (_) => saveAndClose(context, vm.saveUser),
                enabled: vm.canEditUser,
                decoration: InputDecoration(labelText: vm.passwordLabel),
                showsToggle: !vm.keepsPassword,
                onChanged: (String? password) {
                  vm.clearBackendErrors(vm.passwordField);
                  vm.password = password;
                },
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: vm.validatePassword,
              );
            },
          ),
        ] else if (vm.canResetPassword) ...[
          verticalSpacer,
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.tonalIcon(
              onPressed: () => vm.resetPassword(context),
              icon: const Icon(Symbols.lock_reset),
              label: Text(vm.locales.resetPassword),
            ),
          ),
        ],
      ],
    );
  }
}
