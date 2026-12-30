import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/filter/wkd_search_bar.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/main/page_header.dart';
import 'package:mml_admin/view_models/federation/audit.dart';
import 'package:mml_admin/views/federation/audit_table.dart';
import 'package:provider/provider.dart';

/// Table of the federation audit log.
class AuditView extends StatefulWidget {
  /// Notifier which changes when new entries are available on the server.
  final ValueListenable<int> version;

  /// Initializes the view.
  const AuditView({super.key, required this.version});

  @override
  State<AuditView> createState() => _AuditViewState();
}

class _AuditViewState extends State<AuditView> {
  final TextEditingController _search = TextEditingController();
  PageHeaderViewModel? _header;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _header = Provider.of<PageHeaderViewModel?>(context, listen: false);
  }

  @override
  void dispose() {
    _header?.hide(this);
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AuditViewModel>(
      create: (context) => AuditViewModel(widget.version)..init(),
      builder: (context, _) => Scaffold(
        body: Consumer<AuditViewModel>(
          builder: (context, vm, _) {
            var locales = AppLocalizations.of(context)!;
            // While entries are selected, the selection bar replaces the
            // search and the actions, like in the other lists.
            var selecting = vm.selected.isNotEmpty;
            _header?.show(
              this,
              search: selecting ? null : _search,
              onSearch: (text) => vm.filter.message = text,
              actions: selecting
                  ? const []
                  : [
                      IconButton(
                        onPressed: vm.reload,
                        icon: const Icon(Symbols.refresh),
                        tooltip: locales.reload,
                      ),
                    ],
              count: vm.totalCount,
            );
            return Column(
              children: [
                _createHeader(context, vm),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      WkdSpace.s4,
                      WkdSpace.s1,
                      WkdSpace.s4,
                      WkdSpace.s3,
                    ),
                    child: AuditTable(vm: vm),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Creates the bar with the number of selected entries and the actions on
  /// them, as in the lists.
  Widget _selectionBar(BuildContext context, AuditViewModel vm) {
    var locales = AppLocalizations.of(context)!;
    var colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s1),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(WkdShape.medium),
      ),
      child: IconTheme.merge(
        data: IconThemeData(color: colors.onSecondaryContainer),
        child: Row(
          spacing: WkdSpace.s1,
          children: [
            IconButton(
              onPressed: vm.clearSelection,
              icon: const Icon(Symbols.close),
              tooltip: locales.auditSelectionClear,
            ),
            Text(
              locales.selectedCount(vm.selected.length),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: colors.onSecondaryContainer,
              ),
            ),
            const Spacer(),
            if (vm.canDelete)
              IconButton(
                onPressed: () => vm.deleteSelected(context),
                icon: const Icon(Symbols.delete),
                tooltip: locales.auditDeleteSelected,
              ),
          ],
        ),
      ),
    );
  }

  Widget _createHeader(BuildContext context, AuditViewModel vm) {
    var locales = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: WkdSpace.s1,
        horizontal: WkdSpace.s4,
      ),
      child: Column(
        children: [
          if (_header == null) ...[
            Row(
              children: [
                IconButton(
                  onPressed: vm.reload,
                  icon: const Icon(Symbols.refresh),
                  tooltip: locales.reload,
                ),
                Expanded(
                  child: WkdSearchBar(
                    controller: _search,
                    onChanged: (text) => vm.filter.message = text,
                  ),
                ),
              ],
            ),
            verticalSpacer,
          ],
          SizedBox(
            height: WkdSpace.s12,
            child: vm.selected.isNotEmpty
                ? _selectionBar(context, vm)
                : Row(
                    children: [
                      if (vm.filter.isActive)
                        IconButton(
                          icon: const Icon(Symbols.filter_list_off),
                          tooltip: locales.auditFilterReset,
                          onPressed: vm.filter.reset,
                        ),
                      ValueListenableBuilder<bool>(
                        valueListenable: vm.newEntries,
                        builder: (context, available, _) => available
                            ? ActionChip(
                                avatar: const Icon(Symbols.refresh),
                                label: Text(locales.auditNewEntries),
                                onPressed: vm.reload,
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
