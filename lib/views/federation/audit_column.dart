import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/federation/audit_entry.dart';

/// Column of the audit table: its [label], [width] and the [content] of a
/// cell, which may be sorted by [sortField] and filtered with [onFilter].
class AuditColumn {
  /// Name in the header.

  final String label;

  /// Width of the column.
  final double width;

  /// Whether the cells hold numbers, which are aligned to the end.
  final bool numeric;

  /// Field, by which the column is sorted, or null.
  final String? sortField;

  /// Whether the column is filtered.
  final bool filterActive;

  /// Whether the filter excludes its values.
  final bool filterInverted;

  /// Opens the filter of the column.
  final VoidCallback? onFilter;

  /// Removes the filter of the column.
  final VoidCallback? onClearFilter;

  /// Builds the cell of the [AuditEntry].
  final Widget Function(AuditEntry entry) content;

  /// Initializes the column.
  const AuditColumn({
    required this.label,
    required this.content,
    required this.width,
    this.numeric = false,
    this.sortField,
    this.filterActive = false,
    this.filterInverted = false,
    this.onFilter,
    this.onClearFilter,
  });
}
