import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/components/lists/list_pill.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/federation/rule.dart';
import 'package:mml_admin/models/federation/sync_direction.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/federation/federation.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// A rule shown in the list of rules.
class RuleListItem extends ModelBase {
  /// The shown rule.
  final Rule rule;

  /// Locales used to describe the rule.
  final AppLocalizations locales;

  /// Initializes the item.
  RuleListItem(this.rule, this.locales);

  @override
  String getDisplayDescription() {
    return rule.describe(locales);
  }

  @override
  dynamic getIdentifier() {
    return rule.ruleId;
  }

  @override
  String? getSubtitle(BuildContext context) {
    var peers = rule.describePeers(locales);
    if (rule.direction == SyncDirection.outgoing) {
      return peers;
    }

    var groups = rule.groups.isEmpty
        ? locales.unassigned
        : rule.groups.map((g) => g.name).join(', ');
    return '$peers → $groups';
  }

  @override
  String? getMetadata(BuildContext context) {
    return rule.direction == SyncDirection.outgoing
        ? locales.outgoingRule
        : locales.incomingRule;
  }

  @override
  Widget? getMetadataWidget(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final outgoing = rule.direction == SyncDirection.outgoing;
    final (fill, text) = outgoing
        ? (colors.primaryContainer, colors.onPrimaryContainer)
        : (colors.tertiaryContainer, colors.onTertiaryContainer);
    return ListPill(
      text: getMetadata(context)!,
      icon: Icon(
        SyncDirection.icon(rule.direction),
        size: WkdSpace.s4,
        color: text,
      ),
      color: fill,
      textColor: text,
    );
  }

  @override
  Icon? getPrefixIcon(BuildContext context) {
    return Icon(SyncDirection.icon(rule.direction));
  }
}

/// View model of the list of synchronization rules.
class RulesViewModel extends ChangeNotifier {
  /// [FederationService] used to manage the rules.
  final FederationService _service = FederationService.getInstance();

  final PermissionService _permissions = PermissionService.getInstance();

  /// Whether rules can be created.
  bool get canCreate => _permissions.can([Permissions.federationRulesCreate]);

  /// Whether rules can be changed.
  bool get canEdit => _permissions.can([Permissions.federationRulesEdit]);

  /// Whether rules can be deleted.
  bool get canDelete => _permissions.can([Permissions.federationRulesDelete]);

  /// Loads the rules whose description contains the passed [filter].
  Future<ModelList> load(
    BuildContext context, {
    String? filter,
    int? offset,
    int? take,
    dynamic subfilter,
  }) async {
    var locales = AppLocalizations.of(context)!;
    var search = filter?.trim().toLowerCase() ?? '';
    var items = (await _service.getRules())
        .map((rule) => RuleListItem(rule, locales))
        .where(
          (item) =>
              search.isEmpty ||
              item.getDisplayDescription().toLowerCase().contains(search) ||
              item.rule.describePeers(locales).toLowerCase().contains(search),
        )
        .toList();
    return ModelList(items, 0, items.length);
  }

  /// Removes the given [items] after the admin confirmed it.
  Future<bool> delete<T>(BuildContext context, List<T> items) async {
    var shouldDelete = await showDeleteDialog(context);
    if (!shouldDelete) {
      return false;
    }

    try {
      await withProgress(
        () => _service.deleteRules(
          items.whereType<RuleListItem>().map((e) => e.rule.ruleId!).toList(),
        ),
      );
      return true;
    } catch (_) {
      // Do not reload list on error!
      return false;
    }
  }
}
