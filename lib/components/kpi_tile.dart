import 'package:material_ui/material_ui.dart';

/// Tile with a key figure, its label and a note, e.g. the change to the
/// period before. A tooltip describes the key figure. All tiles have the same
/// size.
class KpiTile extends StatelessWidget {
  /// Width of the tile.
  final double width;

  /// Label of the key figure.
  final String label;

  /// Formatted value of the key figure.
  final String value;

  /// Note below the value or null, if there is none. The space of the note is
  /// kept, so all tiles have the same height.
  final String? note;

  /// Icon of the key figure.
  final IconData icon;

  /// Description of the key figure shown in the tooltip.
  final String description;

  /// Exact value shown in the tooltip, if [value] is shortened.
  final String? exact;

  /// Initializes the tile.
  const KpiTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.description,
    this.note,
    this.exact,
    this.width = 208,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var colors = theme.colorScheme;
    var muted = TextStyle(color: colors.onSurfaceVariant);
    return Tooltip(
      message: exact == null || exact == value
          ? '$label\n$description'
          : '$label: $exact\n$description',
      constraints: const BoxConstraints(maxWidth: 320),
      child: SizedBox(
        width: width,
        child: Card.filled(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 20, color: colors.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        label,
                        style: theme.textTheme.labelLarge?.merge(muted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  value,
                  style: theme.textTheme.headlineSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  note ?? '',
                  style: theme.textTheme.bodySmall?.merge(muted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
