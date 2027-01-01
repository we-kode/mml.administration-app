import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/sparkles_animation.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Button at the end of a field, which lets the AI fill it. The sparkles of
/// its icon twinkle while the AI works.
class AiSuggestionButton extends StatelessWidget {
  /// Describes what the AI suggests.
  final String tooltip;

  /// Describes what the AI does at the moment.
  final String busyTooltip;

  /// Whether the AI works at the moment.
  final bool busy;

  /// Starts the suggestion.
  final VoidCallback onPressed;

  /// Initializes the button.
  const AiSuggestionButton({
    super.key,
    required this.tooltip,
    required this.busyTooltip,
    required this.busy,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    var label = busy ? busyTooltip : tooltip;
    return Semantics(
      liveRegion: busy,
      child: IconButton(
        tooltip: label,
        onPressed: busy ? null : onPressed,
        icon: SizedBox.square(
          dimension: _size,
          child: busy
              ? const SparklesAnimation(size: _size)
              : const Icon(Symbols.auto_awesome, size: _size),
        ),
      ),
    );
  }
}

/// Size of the icon and the animation (1.5rem).
const double _size = WkdSpace.s4 * 1.5;
