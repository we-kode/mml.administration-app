import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/inline_status.dart';
import 'package:mml_admin/types/common/inline_status_kind.dart';

/// Shows a [text] with an [icon]; the error, warning and check icons show it as
/// error, warning and success.
class LivestreamNote extends StatelessWidget {
  /// The text.
  final String text;

  /// The icon.
  final IconData icon;

  /// Initializes the note.
  const LivestreamNote(this.text, this.icon, {super.key});

  @override
  Widget build(BuildContext context) {
    return InlineStatus(
      text: text,
      kind: icon == Symbols.error
          ? InlineStatusKind.error
          : icon == Symbols.warning
          ? InlineStatusKind.warning
          : icon == Symbols.check_circle
          ? InlineStatusKind.success
          : InlineStatusKind.info,
    );
  }
}
