import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/components/federation/rule_list_item.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/federation/federation.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/roles/permissions.dart';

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
  Future<bool> delete<T>(BuildContext context, List<T> items) {
    return deleteConfirmed(
      context,
      () => _service.deleteRules(
        items.whereType<RuleListItem>().map((e) => e.rule.ruleId!).toList(),
      ),
    );
  }
}
