import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/federation/audit_entry.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/federation/audit.dart';
import 'package:mml_admin/views/federation/audit_column.dart';

/// Row of an [entry] of the audit table.
class AuditRow extends StatelessWidget {
  /// View model of the audit log.
  final AuditViewModel vm;

  /// The shown entry.
  final AuditEntry entry;

  /// The columns.
  final List<AuditColumn> columns;

  /// Widths of the [columns].
  final List<double> widths;

  /// Whether the details of the entry are shown.
  final bool isOpen;

  /// Shows the details of the entry.
  final VoidCallback onTap;

  /// Width of the checkbox before the columns.
  static const double checkboxWidth = WkdSpace.s12;

  /// Initializes the widget.
  const AuditRow({
    super.key,
    required this.vm,
    required this.entry,
    required this.columns,
    required this.widths,
    required this.isOpen,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    var colors = Theme.of(context).colorScheme;
    var selected = vm.isSelected(entry.entryId);

    return Material(
      color: selected
          ? colors.secondaryContainer
          : isOpen
          ? colors.surfaceContainerHighest
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.outlineVariant)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: checkboxWidth,
                child: Checkbox(
                  value: selected,
                  onChanged: (value) =>
                      vm.select(entry.entryId, value ?? false),
                ),
              ),
              for (var i = 0; i < columns.length; i++)
                SizedBox(
                  width: widths[i],
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: WkdSpace.s2,
                      right: WkdSpace.s4,
                    ),
                    child: Align(
                      alignment: columns[i].numeric
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      // Keeps the tooltips of the cells apart, merged tooltips
                      // break the accessibility tree on Windows.
                      child: Semantics(
                        container: true,
                        child: columns[i].content(entry),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
