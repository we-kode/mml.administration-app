import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/horizontal_spacer.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/federation/audit.dart';

/// Footer of the audit table to change the page and its size.
class AuditFooter extends StatelessWidget {
  /// View model of the audit log.
  final AuditViewModel vm;

  /// Initializes the widget.
  const AuditFooter({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    var locales = MaterialLocalizations.of(context);
    var first = vm.firstRow;
    var last = first + vm.rowsPerPage;
    var total = vm.totalCount;
    var isLastPage = last >= total;

    return SizedBox(
      height: WkdSpace.s4 * 3.5,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(locales.rowsPerPageTitle),
          horizontalSpacer,
          DropdownButton<int>(
            value: vm.rowsPerPage,
            underline: const SizedBox.shrink(),
            items: [
              for (var count in const [25, 50, 100])
                DropdownMenuItem(value: count, child: Text('$count')),
            ],
            onChanged: vm.changeRowsPerPage,
          ),
          const SizedBox(width: WkdSpace.s8),
          Text(
            total == 0
                ? '0'
                : locales.pageRowsInfoTitle(
                    first + 1,
                    isLastPage ? total : last,
                    total,
                    false,
                  ),
          ),
          const SizedBox(width: WkdSpace.s4),
          IconButton(
            icon: const Icon(Symbols.first_page),
            tooltip: locales.firstPageTooltip,
            onPressed: first > 0 ? () => vm.goTo(0) : null,
          ),
          IconButton(
            icon: const Icon(Symbols.chevron_left),
            tooltip: locales.previousPageTooltip,
            onPressed: first > 0 ? () => vm.goTo(first - vm.rowsPerPage) : null,
          ),
          IconButton(
            icon: const Icon(Symbols.chevron_right),
            tooltip: locales.nextPageTooltip,
            onPressed: isLastPage ? null : () => vm.goTo(last),
          ),
          IconButton(
            icon: const Icon(Symbols.last_page),
            tooltip: locales.lastPageTooltip,
            onPressed: isLastPage ? null : () => vm.goTo(total - 1),
          ),
          const SizedBox(width: WkdSpace.s2),
        ],
      ),
    );
  }
}
