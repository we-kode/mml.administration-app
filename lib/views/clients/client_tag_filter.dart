import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/async_select_list_dialog.dart';
import 'package:mml_admin/components/horizontal_spacer.dart';
import 'package:mml_admin/components/list_subfilter_view.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/client_tag_filter.dart';
import 'package:mml_admin/view_models/clients/client_tag_filter.dart';
import 'package:provider/provider.dart';

/// Tag filters for the clients view.
class ClientTagFilterView extends ListSubfilterView {
  final int clients;
  final ClientTagFilter tagFilter;

  /// Whether the server knows the online status of the clients.
  final bool onlineSupported;

  /// Initializes the [ClientTagFilterView].
  const ClientTagFilterView({
    super.key,
    required this.clients,
    required this.tagFilter,
    this.onlineSupported = false,
  }) : super(filter: tagFilter);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ClientTagFilterViewModel>(
      create: (context) => ClientTagFilterViewModel(filter as ClientTagFilter),
      builder: (context, _) {
        var locales = AppLocalizations.of(context)!;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: MediaQuery.of(context).size.width,
            ),
            child: Row(
              children: [
                _createTagFilter(
                  '$clients',
                  Symbols.phone_android_rounded,
                  context,
                ),
                horizontalSpacer,
                _createActiveTagFilter(
                  ClientTagFilters.groups,
                  locales.groups,
                  Symbols.vibration,
                ),
                horizontalSpacer,
                _createActiveTagFilter(
                  ClientTagFilters.onlyNew,
                  locales.onlyNew,
                  Symbols.qr_code_2,
                ),
                horizontalSpacer,
                _createActiveTagFilter(
                  ClientTagFilters.inactive,
                  locales.inactive,
                  Symbols.mobile_off,
                ),
                horizontalSpacer,
                if (onlineSupported) ...[
                  _createActiveTagFilter(
                    ClientTagFilters.online,
                    locales.clientOnline,
                    Symbols.wifi_tethering,
                  ),
                  horizontalSpacer,
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  /// Creates a single tag filter for given [identifier].
  ///
  /// [icon] can be set.
  Widget _createTagFilter(String label, IconData icon, BuildContext context) {
    return Chip(
      side: BorderSide.none,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      label: Text(label),
      avatar: Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant),
    );
  }

  // Creates a single tag filter for given [identifier], which can be activated and deactivated.
  //
  // [icon] can be set.
  Widget _createActiveTagFilter(
    String identifier,
    String label,
    IconData icon,
  ) {
    return Consumer<ClientTagFilterViewModel>(
      builder: (context, vm, child) {
        final isActive = vm.tagFilter.isNotEmpty(identifier);
        final activeColor = Theme.of(context).colorScheme.onPrimaryContainer;
        return InputChip(
          label: Text(
            isActive && vm.tagFilter.isInverted(identifier)
                ? AppLocalizations.of(context)!.excludedTag(label)
                : label,
          ),
          labelStyle: isActive ? TextStyle(color: activeColor) : null,
          side: BorderSide.none,
          backgroundColor: isActive
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          avatar: Icon(
            icon,
            color: isActive
                ? activeColor
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          deleteIconColor: isActive ? activeColor : null,
          onPressed: () => _handleFilter(identifier, context, vm),
          onDeleted: vm.tagFilter.isNotEmpty(identifier)
              ? () => {vm.clear(identifier)}
              : null,
        );
      },
    );
  }

  /// Creates an [AsyncSelectListDialog] to handle list filters.
  Future _handleFilter(
    String identifier,
    BuildContext context,
    ClientTagFilterViewModel vm,
  ) async {
    if (identifier == ClientTagFilters.groups) {
      var selectedValues = await showDialog(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          return AsyncSelectListDialog(
            loadData: ({filter, offset, take}) =>
                vm.load(identifier, filter: filter, offset: offset, take: take),
            initialSelected: vm.tagFilter[identifier],
            initialExcluded: vm.tagFilter.isInverted(identifier),
          );
        },
      );
      if (selectedValues is! (List<dynamic>, bool)) {
        return;
      }

      final (values, excluded) = selectedValues;
      vm.updateFilter(identifier, values, inverted: excluded);
    } else {
      var value = !(vm.tagFilter[identifier] as bool);
      vm.updateFilter(identifier, value);
    }
  }
}
