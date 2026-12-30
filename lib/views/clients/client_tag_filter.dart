import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/filter/filter_tag_bar.dart';
import 'package:mml_admin/components/filter/tag_filter_chip.dart';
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

  /// Whether the server knows clients, which wait for the approval.
  final bool pendingSupported;

  /// Number of the clients, which match the filters.
  final int clients;

  /// Initializes the [ClientTagFilterView].
  const ClientTagFilterView({
    super.key,
    required this.tagFilter,
    required this.clients,
    this.onlineSupported = false,
    this.pendingSupported = false,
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
              TagFilterChip(
                viewModel: vm,
                identifier: ClientTagFilters.groups,
                label: locales.groups,
                icon: Symbols.vibration,
                load: ({filter, offset, take}) => vm.load(
                  ClientTagFilters.groups,
                  filter: filter,
                  offset: offset,
                  take: take,
                ),
              ),
              TagFilterChip(
                viewModel: vm,
                identifier: ClientTagFilters.onlyNew,
                label: locales.onlyNew,
                icon: Symbols.qr_code_2,
              ),
              TagFilterChip(
                viewModel: vm,
                identifier: ClientTagFilters.inactive,
                label: locales.inactive,
                icon: Symbols.mobile_off,
              ),
              if (pendingSupported)
                TagFilterChip(
                  viewModel: vm,
                  identifier: ClientTagFilters.pending,
                  label: locales.clientPending,
                  icon: Symbols.hourglass_top,
                ),
              if (onlineSupported)
                TagFilterChip(
                  viewModel: vm,
                  identifier: ClientTagFilters.online,
                  label: locales.clientOnline,
                  icon: Symbols.wifi_tethering,
                ),
            ],
          ),
        );
      },
    );
  }
}
