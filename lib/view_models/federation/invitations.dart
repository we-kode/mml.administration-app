import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/federation/invitation.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/federation/federation.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/federation/federation_action.dart';

/// View model of the list of open invitations.
class InvitationsViewModel extends ChangeNotifier {
  /// [FederationService] used to manage the invitations.
  final FederationService _service = FederationService.getInstance();

  final PermissionService _permissions = PermissionService.getInstance();

  /// Whether invitations can be created.
  bool get canCreate =>
      _permissions.can([Permissions.federationInvitationsCreate]);

  /// Whether invitations can be deleted.
  bool get canDelete =>
      _permissions.can([Permissions.federationInvitationsDelete]);

  /// Loads the open invitations.
  Future<ModelList> load({
    String? filter,
    int? offset,
    int? take,
    dynamic subfilter,
  }) {
    return _service.getInvitations();
  }

  /// Creates a new invitation, which stays valid for [validityHours]. Returns
  /// the invitation containing the code or null on errors.
  Future<Invitation?> create(BuildContext context, int validityHours) {
    var locales = AppLocalizations.of(context)!;
    return runFederationAction(locales, () async {
      var invitation = await withProgress(
        () => _service.createInvitation(validityHours),
      );
      return invitation;
    });
  }

  /// Revokes the given [invitations] after the admin confirmed it.
  Future<bool> delete<T>(BuildContext context, List<T> invitations) {
    return deleteConfirmed(
      context,
      () => _service.deleteInvitations(
        invitations.whereType<Invitation>().map((e) => e.invitationId).toList(),
      ),
    );
  }
}
