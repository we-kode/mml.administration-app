import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Row, which tests a connection: the result of the last test on the left
/// and the button starting the test on the right.
class ConnectionTest extends StatelessWidget {
  /// Label of the button.
  final String label;

  /// Explanation of the test shown as tooltip of the button.
  final String? tooltip;

  /// Whether the test runs, which shows a progress in the button.
  final bool testing;

  /// Starts the test. Null disables the button.
  final VoidCallback? onTest;

  /// Result of the last test or null, if it was not tested yet.
  final Widget? result;

  /// Initializes the row.
  const ConnectionTest({
    super.key,
    required this.label,
    required this.onTest,
    this.tooltip,
    this.testing = false,
    this.result,
  });

  @override
  Widget build(BuildContext context) {
    var button = FilledButton.tonalIcon(
      onPressed: testing ? null : onTest,
      icon: testing
          ? const SizedBox.square(
              dimension: WkdSpace.s4,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Symbols.network_check),
      label: Text(label),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: WkdSpace.s3,
      children: [
        Expanded(child: result ?? const SizedBox.shrink()),
        tooltip == null ? button : Tooltip(message: tooltip, child: button),
      ],
    );
  }
}
