import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/subfilter.dart';
import 'package:mml_admin/models/federation/peer.dart';
import 'package:mml_admin/view_models/federation/overview.dart';
import 'package:mml_admin/views/federation/audit.dart';
import 'package:mml_admin/views/federation/invitations.dart';
import 'package:mml_admin/views/federation/peer.dart';
import 'package:mml_admin/views/federation/register.dart';
import 'package:mml_admin/views/federation/rules.dart';
import 'package:provider/provider.dart';

/// Screen to manage partner instances, invitations and the audit log of the
/// synchronization.
class SyncOverviewScreen extends StatelessWidget {
  /// Initializes the instance.
  const SyncOverviewScreen({super.key});

  /// Builds the sync screen.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SyncOverviewViewModel>(
      create: (context) => SyncOverviewViewModel(),
      builder: (context, _) {
        var vm = Provider.of<SyncOverviewViewModel>(context, listen: false);
        return FutureBuilder<String?>(
          future: vm.instance,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasError && snapshot.data == null) {
              return Center(
                child: Text(AppLocalizations.of(context)!.syncUnsupported),
              );
            }

            return _createSections(vm);
          },
        );
      },
    );
  }

  Widget _createSections(SyncOverviewViewModel vm) {
    return ValueListenableBuilder<SyncSection>(
      valueListenable: vm.section,
      builder: (context, section, _) {
        switch (section) {
          case SyncSection.invitations:
            return InvitationsView(
              key: const ValueKey(SyncSection.invitations),
            );
          case SyncSection.peers:
            return ValueListenableBuilder<int>(
              valueListenable: vm.peersVersion,
              builder: (context, version, _) =>
                  _createPeers(context, vm, version),
            );
          case SyncSection.rules:
            return RulesView(key: const ValueKey(SyncSection.rules));
          case SyncSection.audit:
            return AuditView(
              key: const ValueKey(SyncSection.audit),
              version: vm.auditVersion,
            );
        }
      },
    );
  }

  Widget _createPeers(
    BuildContext context,
    SyncOverviewViewModel vm,
    int version,
  ) {
    return AsyncListView(
      key: ValueKey(version),
      deleteItems: vm.canUnlink
          ? <T>(List<T> items) => vm.unlink(context, items)
          : null,
      showAddButton: vm.canRegister,
      addItem: () async {
        return await showSideSheet(
              context: context,
              builder: (BuildContext context) => const PeerRegisterDialog(),
            ) ??
            false;
      },
      editItem: (ModelBase peer, Subfilter? subfilter) async {
        return await showSideSheet(
              context: context,
              builder: (BuildContext context) => PeerDialog(peer: peer as Peer),
            ) ??
            false;
      },
      loadData: vm.load,
    );
  }
}
