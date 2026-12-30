import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/federation/peer.dart';
import 'package:mml_admin/models/federation/peer_state.dart';
import 'package:mml_admin/models/federation/rule.dart';
import 'package:mml_admin/models/federation/sync_direction.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/federation/peer.dart';
import 'package:provider/provider.dart';

/// Side sheet showing a partner with its registration state and the rules which
/// apply to it.
class PeerDialog extends StatelessWidget {
  /// The shown partner.
  final Peer peer;

  /// Initializes the sheet.
  const PeerDialog({super.key, required this.peer});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PeerViewModel>(
      create: (context) => PeerViewModel(peer),
      builder: (context, _) {
        var vm = Provider.of<PeerViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;

        return FormPane(
          title: locales.showInstance,
          readOnly: true,
          onClose: () => Navigator.pop(context, false),
          actions: _createActions(context, vm, locales),
          child: AsyncContent<bool>(
            load: () => vm.init(context),
            builder: (context, result) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_stateInfo(locales) case var info?)
                    Text(
                      info,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ..._createInfo(context, locales),
                  verticalSpacer,
                  _createRules(
                    context,
                    vm.outgoingRules,
                    locales.outgoingRules,
                    '${locales.outgoingRulesInfo}\n\n${locales.peerRulesInfo}',
                  ),
                  verticalSpacer,
                  _createRules(
                    context,
                    vm.incomingRules,
                    locales.incomingRules,
                    '${locales.incomingRulesInfo}\n\n${locales.peerRulesInfo}',
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  List<Widget> _createInfo(BuildContext context, AppLocalizations locales) {
    var format = DateFormat.yMd().add_Hm();
    var vm = Provider.of<PeerViewModel>(context, listen: false);
    return [
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Symbols.link),
        title: Text(peer.baseUrl),
        subtitle: Text(peer.stateName(locales)),
        trailing:
            peer.isPendingApproval ||
                peer.state == PeerState.rejected ||
                !vm.canChangeAddress
            ? null
            : IconButton(
                onPressed: () => vm.changeAddress(context),
                icon: const Icon(Symbols.edit),
                tooltip: locales.changeAddress,
              ),
      ),
      if (peer.jwksUpdatedAt != null)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Symbols.key),
          title: Text(
            locales.peerKeysUpdatedAt(
              format.format(peer.jwksUpdatedAt!.toLocal()),
            ),
          ),
        ),
    ];
  }

  String? _stateInfo(AppLocalizations locales) {
    return switch (peer.state) {
      PeerState.pendingApproval => locales.peerPendingApprovalInfo,
      PeerState.requested => locales.peerRequestedInfo,
      _ => null,
    };
  }

  Widget _createRules(
    BuildContext context,
    List<Rule> rules,
    String title,
    String info,
  ) {
    var locales = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FormSectionTitle(title, info: info),
        if (rules.isEmpty)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(locales.peerNoRules),
          ),
        ...rules.map(
          (rule) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(SyncDirection.icon(rule.direction)),
            title: Text(rule.describe(locales)),
            subtitle: Text(
              rule.direction == SyncDirection.incoming
                  ? '${rule.describePeers(locales)} → ${rule.groups.isEmpty ? locales.unassigned : rule.groups.map((g) => g.name).join(', ')}'
                  : rule.describePeers(locales),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _createActions(
    BuildContext context,
    PeerViewModel vm,
    AppLocalizations locales,
  ) {
    return [
      if (peer.isPendingApproval) ...[
        if (vm.canApprove) ...[
          TextButton(
            onPressed: () => vm.reject(context),
            child: Text(locales.reject),
          ),
          const SizedBox(width: WkdSpace.s2),
          FilledButton(
            onPressed: () => vm.approve(context),
            child: Text(locales.approve),
          ),
        ],
      ] else if (vm.canUnlink)
        TextButton(
          onPressed: () => vm.unlink(context),
          child: Text(locales.unlink),
        ),
    ];
  }
}
