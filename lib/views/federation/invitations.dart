import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/components/forms/copy_field.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/federation/invitation.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/subfilter.dart';
import 'package:mml_admin/view_models/federation/invitations.dart';
import 'package:provider/provider.dart';

/// List of the open invitations for partners.
class InvitationsView extends StatelessWidget {
  /// Initializes the view.
  const InvitationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<InvitationsViewModel>(
      create: (context) => InvitationsViewModel(),
      builder: (context, _) {
        var vm = Provider.of<InvitationsViewModel>(context, listen: false);

        return AsyncListView(
          loadData: vm.load,
          deleteItems: vm.canDelete
              ? <T>(List<T> items) => vm.delete(context, items)
              : null,
          showAddButton: vm.canCreate,
          addItem: () async {
            return await showSideSheet<bool>(
                  context: context,
                  builder: (context) => InvitationDialog(vm: vm),
                ) ??
                false;
          },
          editItem: (ModelBase item, Subfilter? subfilter) async => false,
        );
      },
    );
  }
}

/// Form, shown in a side sheet, which creates a new invitation in two steps:
/// choosing its validity and showing its address and code. Returns true if
/// an invitation was created.
class InvitationDialog extends StatefulWidget {
  /// The view model creating the invitation.
  final InvitationsViewModel vm;

  /// Initializes the form.
  const InvitationDialog({super.key, required this.vm});

  @override
  State<InvitationDialog> createState() => _InvitationDialogState();
}

class _InvitationDialogState extends State<InvitationDialog> {
  Invitation? _invitation;
  int _validityHours = invitationValidities.first;

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var invitation = _invitation;
    return FormPane(
      title: locales.invitationNew,
      requireChange: false,
      saveLabel: invitation == null ? locales.create : locales.close,
      onClose: () => Navigator.pop(context, invitation != null),
      onSave: invitation == null ? _create : () => Navigator.pop(context, true),
      steps: [locales.invitationValidity, locales.invitationCode],
      currentStep: invitation == null ? 0 : 1,
      child: invitation == null
          ? _validity(context, locales)
          : _code(context, locales, invitation),
    );
  }

  Widget _validity(BuildContext context, AppLocalizations locales) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(locales.invitationNewInfo),
        verticalSpacer,
        DropdownButtonFormField<int>(
          initialValue: _validityHours,
          decoration: InputDecoration(
            labelText: locales.invitationValidity.required,
          ),
          items: [
            for (var hours in invitationValidities)
              DropdownMenuItem(
                value: hours,
                child: Text(
                  hours < 48
                      ? locales.durationHours(hours)
                      : locales.durationDays(hours ~/ 24),
                ),
              ),
          ],
          onChanged: (hours) =>
              setState(() => _validityHours = hours ?? _validityHours),
        ),
      ],
    );
  }

  Widget _code(
    BuildContext context,
    AppLocalizations locales,
    Invitation invitation,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          locales.invitationInfo(
            DateFormat.yMd().add_Hm().format(invitation.expiresAt.toLocal()),
          ),
        ),
        verticalSpacer,
        CopyField(
          label: locales.invitationAddress,
          value: invitation.baseUrl ?? '',
        ),
        verticalSpacer,
        CopyField(
          label: locales.invitationCode,
          value: invitation.code ?? '',
          monospace: true,
        ),
      ],
    );
  }

  Future<void> _create() async {
    var invitation = await widget.vm.create(context, _validityHours);
    if (invitation != null && mounted) {
      setState(() => _invitation = invitation);
    }
  }
}
