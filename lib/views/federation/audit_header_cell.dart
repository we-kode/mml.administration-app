import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/federation/audit.dart';
import 'package:mml_admin/views/federation/audit_column.dart';

/// Header of a [column] of the audit table, which sorts and filters it.
class AuditHeaderCell extends StatelessWidget {
  /// View model of the audit log.
  final AuditViewModel vm;

  /// The column.
  final AuditColumn column;

  /// Initializes the widget.
  const AuditHeaderCell({super.key, required this.vm, required this.column});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var sort = column.sortField == null
        ? null
        : vm.filter.sortOf(column.sortField!);
    var label = Row(
      mainAxisAlignment: column.numeric
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      children: [
        Flexible(
          child: Text(
            column.label,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
        ),
        if (sort != null) ...[
          Icon(
            sort.descending ? Symbols.arrow_downward : Symbols.arrow_upward,
            size: WkdSpace.s4,
          ),
          if (vm.filter.sort.length > 1)
            Text('${sort.priority}', style: theme.textTheme.labelSmall),
        ],
      ],
    );

    return Row(
      children: [
        Flexible(
          child: column.sortField == null
              ? label
              : InkWell(
                  onTap: () => vm.filter.cycleSort(column.sortField!),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: WkdSpace.s2),
                    child: label,
                  ),
                ),
        ),
        if (column.onFilter != null)
          _iconButton(
            icon: Icon(
              column.filterActive && column.filterInverted
                  ? Symbols.filter_list_off
                  : Symbols.filter_list,
              fill: column.filterActive ? 1 : 0,
              color: column.filterActive ? theme.colorScheme.primary : null,
            ),
            tooltip: AppLocalizations.of(context)!.filter,
            onPressed: column.onFilter!,
          ),
        if (column.filterActive)
          _iconButton(
            icon: const Icon(Symbols.close),
            tooltip: AppLocalizations.of(context)!.auditFilterRemove,
            onPressed: column.onClearFilter!,
          ),
      ],
    );
  }

  static Widget _iconButton({
    required Widget icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      icon: icon,
      tooltip: tooltip,
      iconSize: 18,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(
        width: WkdSpace.s4 * 1.75,
        height: WkdSpace.s4 * 1.75,
      ),
      onPressed: onPressed,
    );
  }
}
