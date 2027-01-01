import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/components/common/mouse_drag_scroll.dart';
import 'package:mml_admin/components/forms/save_and_close.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/components/common/check_animation.dart';
import 'package:mml_admin/components/clients/confirmation_step.dart';
import 'package:mml_admin/components/clients/connection_qr_code.dart';
import 'package:mml_admin/components/dialogs/pending_client_dialog.dart';
import 'package:mml_admin/components/common/zoomable_image.dart';
import 'package:mml_admin/components/lists/selection_checklist.dart';
import 'package:mml_admin/components/common/error_animation.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/types/clients/confirmation_result.dart';
import 'package:mml_admin/types/clients/pending_decision.dart';
import 'package:mml_admin/view_models/clients/register.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

class ClientRegisterDialog extends StatelessWidget {
  /// Initializes the instance.
  const ClientRegisterDialog({super.key});

  /// Builds the clients registration screen.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ClientsRegisterViewModel>(
      create: (context) => ClientsRegisterViewModel(),
      builder: (context, _) {
        var vm = Provider.of<ClientsRegisterViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;

        var content = FutureBuilder(
          future: vm.init(context),
          builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
            if (!snapshot.hasData) {
              return _connecting(locales);
            }

            return snapshot.data!
                ? _createRegisterForm(context, vm)
                : Container();
          },
        );
        return Consumer<ClientsRegisterViewModel>(
          builder: (context, vm, child) => FormPane(
            title: vm.state != RegistrationState.preCheck
                ? locales.registerClient
                : locales.similarClients,
            requireChange: false,
            saveLabel:
                vm.state == RegistrationState.register &&
                    (vm.client?.isPending ?? false)
                ? locales.approveClient
                : null,
            onClose:
                vm.state == RegistrationState.register ||
                    vm.state == RegistrationState.confirm ||
                    vm.state == RegistrationState.preCheck ||
                    vm.state == RegistrationState.scan
                ? () => _abort(context, vm)
                : null,
            onSave: vm.state == RegistrationState.register
                ? () => saveAndClose(context, vm.saveClient)
                : vm.state == RegistrationState.preCheck
                ? vm.preCheckFinished
                : null,
            readOnly:
                vm.state == RegistrationState.scan ||
                vm.state == RegistrationState.success ||
                vm.state == RegistrationState.confirm ||
                vm.state == RegistrationState.error,
            steps: [
              locales.registerStepScan,
              if (vm.usesCode) locales.registerStepConfirm,
              locales.registerStepCheck,
              locales.registerStepData,
            ],
            currentStep: _step(vm),
            child: child,
          ),
          child: content,
        );
      },
    );
  }

  Widget _createRegisterForm(
    BuildContext context,
    ClientsRegisterViewModel vm,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Consumer<ClientsRegisterViewModel>(
          builder: (context, value, child) {
            return value.registration == null
                ? _connecting(value.locales)
                : _actualState(context, value);
          },
        ),
      ],
    );
  }

  Widget _connecting(AppLocalizations locales) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        verticalSpacer,
        Text(locales.connectingToServer),
      ],
    );
  }

  Widget _actualState(BuildContext context, ClientsRegisterViewModel vm) {
    switch (vm.state) {
      case RegistrationState.scan:
        return Center(
          child: SizedBox.square(
            dimension: _qrSize,
            child: ZoomableImage.live(
              listenable: vm,
              label: vm.locales.enlargeQrCode,
              builder: (_) => vm.state == RegistrationState.scan
                  ? ConnectionQrCode(data: vm.registration.toString())
                  : null,
            ),
          ),
        );
      case RegistrationState.success:
        return Container(
          alignment: Alignment.center,
          height: _qrSize,
          child: CheckAnimation(
            onStop: () async {
              await vm.stopAnimation();
            },
          ),
        );
      case RegistrationState.confirm:
        return ConfirmationStep(
          client: vm.client!,
          isWrong: vm.isCodeWrong,
          onConfirm: ({code, withoutCode = false}) async {
            final nav = Navigator.of(context);
            if (await vm.confirm(code: code, withoutCode: withoutCode) ==
                ConfirmationResult.rejected) {
              nav.pop(true);
            }
          },
          onReject: () => _reject(context, vm),
        );
      case RegistrationState.preCheck:
        return SizedBox(
          height: _qrSize * 1.5,
          child: Consumer<ClientsRegisterViewModel>(
            builder: (context, value, child) {
              return ListView.separated(
                separatorBuilder: (context, index) {
                  return const Divider(height: 1);
                },
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text.rich(
                      TextSpan(
                        text: vm.similarClients[index]!.getDisplayDescription(),
                        children: [
                          TextSpan(
                            text:
                                ' (${vm.similarClients[index]!.getDisplayDescriptionSuffix(context)})',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MouseDragScroll(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.only(top: WkdSpace.s1),
                            child: Text(
                              vm.similarClients[index]!.getSubtitle(context)!,
                              overflow: TextOverflow.fade,
                              maxLines: 1,
                              softWrap: false,
                            ),
                          ),
                        ),
                      ],
                    ),
                    trailing: Wrap(
                      spacing: 2,
                      children: [
                        IconButton(
                          onPressed: () {
                            vm.assignClient(index);
                          },
                          icon: const Icon(Symbols.content_copy),
                          tooltip: AppLocalizations.of(context)!.assign,
                        ),
                        IconButton(
                          onPressed: () {
                            vm.assignAndDeleteClient(index, context);
                          },
                          icon: const Icon(Symbols.delete_sweep),
                          tooltip: AppLocalizations.of(
                            context,
                          )!.assignAndRemove,
                        ),
                        IconButton(
                          onPressed: () {
                            vm.deleteClient(index, context);
                          },
                          icon: const Icon(Symbols.delete),
                          tooltip: AppLocalizations.of(context)!.remove,
                        ),
                      ],
                    ),
                  );
                },
                itemCount: vm.similarClients.length,
              );
            },
          ),
        );
      case RegistrationState.register:
        return Form(
          key: vm.formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                onFieldSubmitted: (_) => saveAndClose(context, vm.saveClient),
                initialValue: vm.client!.displayName,
                decoration: InputDecoration(
                  labelText: vm.locales.displayName.required,
                ),
                onChanged: (String? displayName) {
                  vm.client!.displayName = displayName;
                },
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: vm.validateDisplayName,
              ),
              verticalSpacer,
              TextFormField(
                onFieldSubmitted: (_) => saveAndClose(context, vm.saveClient),
                initialValue: vm.client!.deviceIdentifier,
                decoration: InputDecoration(
                  labelText: vm.locales.deviceName.required,
                ),
                onChanged: (String? deviceIdentifier) {
                  vm.client!.deviceIdentifier = deviceIdentifier;
                },
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: vm.validateDeviceIdentifier,
              ),
              FormSectionTitle(vm.locales.groups),
              SelectionChecklist(
                load: vm.getGroups,
                selected: vm.client!.groups,
                onChanged: (items) =>
                    vm.client!.groups = items.map((e) => e as Group).toList(),
              ),
            ],
          ),
        );
      case RegistrationState.error:
        return Container(
          alignment: Alignment.center,
          height: _qrSize,
          child: ErrorAnimation(
            onStop: () async => Navigator.pop(context, true),
          ),
        );
    }
  }

  Future<void> _abort(BuildContext context, ClientsRegisterViewModel vm) async {
    var nav = Navigator.of(context);
    final isPending = vm.client?.isPending ?? false;
    if (isPending) {
      final decision = await showPendingClientDialog(context);
      if (decision == null ||
          (decision == PendingDecision.reject && !await vm.reject())) {
        return;
      }
    }

    await vm.abort();
    nav.pop(isPending);
  }

  Future<void> _reject(
    BuildContext context,
    ClientsRegisterViewModel vm,
  ) async {
    final nav = Navigator.of(context);
    if (await vm.reject()) {
      await vm.abort();
      nav.pop(true);
    }
  }

  /// Returns the current step of the registration.
  int _step(ClientsRegisterViewModel vm) => switch (vm.state) {
    RegistrationState.scan || RegistrationState.error => 0,
    // The scan is done, the next step follows after the animation.
    RegistrationState.success || RegistrationState.confirm => 1,
    RegistrationState.preCheck => vm.usesCode ? 2 : 1,
    RegistrationState.register => vm.usesCode ? 3 : 2,
  };
}

/// Size of the QR code (16.5rem).
const double _qrSize = WkdSpace.s4 * 16.5;
