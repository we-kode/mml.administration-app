import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Info icon showing the [message] when hovered or tapped.
class InfoTooltip extends StatelessWidget {
  /// The shown information.
  final String message;

  /// Initializes the icon.
  const InfoTooltip({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: message,
      constraints: const BoxConstraints(maxWidth: 420),
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s2),
        child: Icon(
          Symbols.info,
          size: WkdSpace.s4,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
