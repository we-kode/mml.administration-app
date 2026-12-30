import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/async_select_list_dialog.dart';
import 'package:mml_admin/components/filter/filter_tag_bar.dart';
import 'package:mml_admin/components/filter/filter_tag_chip.dart';
import 'package:mml_admin/components/lists/list_subfilter_view.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/clients/client_tag_filter.dart';
import 'package:mml_admin/view_models/clients/client_tag_filter.dart';
import 'package:provider/provider.dart';

/// Tag filters for the clients view.
class ClientTagFilterView extends ListSubfilterView {
  /// The filter, which the chips change.
  final ClientTagFilter tagFilter;

  /// Whether the server knows the online status of the clients.
  final bool onlineSupported;

  /// Number of the clients, which match the filters.
  final int clients;

  /// Initializes the [ClientTagFilterView].
  const ClientTagFilterView({
    super.key,
    required this.tagFilter,
    required this.clients,
    this.onlineSupported = false,
  }) : super(filter: tagFilter);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ClientTagFilterViewModel>(
      create: (context) => ClientTagFilterViewModel(filter as ClientTagFilter),
      builder: (context, _) {
        var locales = AppLocalizations.of(context)!;

        final colors = Theme.of(context).colorScheme;
        return Consumer<ClientTagFilterViewModel>(
          builder: (context, vm, _) => FilterTagBar(
            leading: [
              Chip(
                side: BorderSide.none,
                backgroundColor: colors.surfaceContainerHighest,
                avatar: Icon(
                  Symbols.phone_android_rounded,
                  color: colors.onSurfaceVariant,
                ),
                label: Text(
                  MaterialLocalizations.of(context).formatDecimal(clients),
                ),
              ),
            ],
            onClear: vm.tagFilter.hasFilters ? vm.clearFilters : null,
            tags: [
              _tag(
                context,
                vm,
                ClientTagFilters.groups,
                locales.groups,
                Symbols.vibration,
              ),
              _tag(
                context,
                vm,
                ClientTagFilters.onlyNew,
                locales.onlyNew,
                Symbols.qr_code_2,
              ),
              _tag(
                context,
                vm,
                ClientTagFilters.inactive,
                locales.inactive,
                Symbols.mobile_off,
              ),
              if (onlineSupported)
                _tag(
                  context,
                  vm,
                  ClientTagFilters.online,
                  locales.clientOnline,
                  Symbols.wifi_tethering,
                ),
            ],
          ),
        );
      },
    );
  }

  /// Creates the filter tag of the given [identifier].
  Widget _tag(
    BuildContext context,
    ClientTagFilterViewModel vm,
    String identifier,
    String label,
    IconData icon,
  ) {
    final values = vm.tagFilter[identifier];
    return FilterTagChip(
      label: label,
      icon: icon,
      active: vm.tagFilter.isNotEmpty(identifier),
      excluded: vm.tagFilter.isInverted(identifier),
      value: values is List && values.isNotEmpty ? '${values.length}' : null,
      onPressed: () => _handleFilter(identifier, context, vm),
      onCleared: () => vm.clear(identifier),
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
