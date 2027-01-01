import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/theme/wkd_status_colors.dart';
import 'package:mml_admin/types/common/inline_status_kind.dart';
import 'package:mml_admin/theme/wkd_size.dart';

/// Result or note shown in one line with an icon and a colored [text], e.g.
/// the result of testing a connection next to the test button.
class InlineStatus extends StatelessWidget {
  /// The shown text.
  final String text;

  /// Kind of the status, which chooses the icon and the color.
  final InlineStatusKind kind;

  /// Initializes the status.
  const InlineStatus({super.key, required this.text, required this.kind});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final status = Theme.of(context).extension<WkdStatusColors>()!;
    final (icon, color) = switch (kind) {
      InlineStatusKind.success => (Symbols.check_circle, status.success),
      InlineStatusKind.warning => (Symbols.warning, status.warning),
      InlineStatusKind.error => (Symbols.error, colors.error),
      InlineStatusKind.info => (Symbols.info, colors.onSurfaceVariant),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: WkdSpace.s2,
      children: [
        Icon(icon, size: WkdSize.iconSmall, fill: 1, color: color),
        Expanded(
          child: Text(text, style: TextStyle(color: color)),
        ),
      ],
    );
  }
}
