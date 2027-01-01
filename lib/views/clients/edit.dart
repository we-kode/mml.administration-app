import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/clients/confirmation_step.dart';
import 'package:mml_admin/components/forms/save_and_close.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/lists/selection_checklist.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/types/clients/client_confirmation.dart';
import 'package:mml_admin/types/clients/confirmation_result.dart';
import 'package:mml_admin/view_models/clients/edit.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// Edit screen of the client of the music lib.
class ClientEditDialog extends StatelessWidget {
  /// Id of the client to be edited.
  final String? clientId;

  /// Initializes the instance.
  const ClientEditDialog({super.key, required this.clientId});

  /// Builds the clients editing screen.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ClientsEditViewModel>(
      create: (context) => ClientsEditViewModel(),
      builder: (context, _) {
        var vm = Provider.of<ClientsEditViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;

        return AsyncContent<bool>(
          load: () => vm.init(context, clientId),
          frame: (context, state) =>
              FormPane(title: locales.editClient, child: state),
          builder: (context, loaded) {
            if (!loaded) {
              return FormPane(
                title: locales.editClient,
                child: const SizedBox.shrink(),
              );
            }

            return Consumer<ClientsEditViewModel>(
              builder: (context, vm, _) =>
                  vm.canApprove &&
                      vm.client.confirmation != ClientConfirmation.off
                  ? _confirmation(context, vm)
                  : _form(context, vm),
            );
          },
        );
      },
    );
  }

  Widget _confirmation(BuildContext context, ClientsEditViewModel vm) =>
      FormPane(
        title: vm.locales.approveClientTitle,
        readOnly: true,
        onClose: () => Navigator.pop(context, false),
        child: ConfirmationStep(
          client: vm.client,
          isWrong: vm.isCodeWrong,
          onConfirm: ({code, withoutCode = false}) async {
            final nav = Navigator.of(context);
            if (await vm.confirm(code: code, withoutCode: withoutCode) ==
                ConfirmationResult.rejected) {
              nav.pop(true);
            }
          },
          onReject: () => _reject(context, vm),
        ),
      );

  Future<void> _reject(BuildContext context, ClientsEditViewModel vm) async {
    final nav = Navigator.of(context);
    if (await vm.reject()) {
      nav.pop(true);
    }
  }

  Widget _form(BuildContext context, ClientsEditViewModel vm) {
    final locales = vm.locales;
    return Form(
      key: vm.formKey,
      child: FormPane(
        title: vm.canApprove ? locales.approveClientTitle : locales.editClient,
        requireChange: !vm.canApprove,
        saveLabel: vm.canApprove ? locales.approveClient : null,
        actions: [
          if (vm.canApprove)
            TextButton(
              onPressed: () => _reject(context, vm),
              child: Text(locales.rejectClient),
            ),
        ],
        onClose: () => Navigator.pop(context, false),
        onSave: () => saveAndClose(context, vm.saveClient),
        tabs: [
          (Tab(text: locales.general), _createEditForm(context, vm)),
          (
            Tab(text: locales.groups),
            SelectionChecklist(
              load: vm.getGroups,
              selected: vm.client.groups,
              editable: vm.canAssignGroups,
              onChanged: (items) =>
                  vm.client.groups = items.map((e) => e as Group).toList(),
            ),
          ),
        ],
      ),
    );
  }

  /// Creates the fields of the client.
  Widget _createEditForm(BuildContext context, ClientsEditViewModel vm) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          enabled: vm.canEdit,
          onFieldSubmitted: (_) => saveAndClose(context, vm.saveClient),
          initialValue: vm.client.displayName,
          decoration: InputDecoration(
            labelText: vm.locales.displayName.required,
          ),
          onChanged: (String? displayName) {
            vm.clearBackendErrors(vm.displayNameField);
            vm.client.displayName = displayName;
          },
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: vm.validateDisplayName,
        ),
        verticalSpacer,
        TextFormField(
          enabled: vm.canEdit,
          onFieldSubmitted: (_) => saveAndClose(context, vm.saveClient),
          initialValue: vm.client.deviceIdentifier,
          decoration: InputDecoration(
            labelText: vm.locales.deviceName.required,
          ),
          onChanged: (String? deviceIdentifier) {
            vm.clearBackendErrors(vm.deviceNameField);
            vm.client.deviceIdentifier = deviceIdentifier;
          },
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: vm.validateDeviceIdentifier,
        ),
      ],
    );
  }
}
