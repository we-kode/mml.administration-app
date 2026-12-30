import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/livestreams/livestream_control.dart';
import 'package:mml_admin/types/livestreams/livestream_state.dart';

/// Starts a stopped livestream or stops a started one, like the play button
/// of a record. The new state arrives over the livestream hub.
class LivestreamStartButton extends StatefulWidget {
  /// Id of the livestream.
  final String id;

  /// Current state of the livestream.
  final LivestreamState state;

  /// Initializes the button.
  const LivestreamStartButton({
    super.key,
    required this.id,
    required this.state,
  });

  @override
  State<LivestreamStartButton> createState() => _LivestreamStartButtonState();
}

class _LivestreamStartButtonState extends State<LivestreamStartButton> {
  final LivestreamControlViewModel _vm = LivestreamControlViewModel();

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_vm.canControl) {
      return const SizedBox.shrink();
    }

    final locales = AppLocalizations.of(context)!;
    final stopped = widget.state == LivestreamState.stopped;
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) => IconButton(
        tooltip: stopped ? locales.livestreamStart : locales.livestreamStop,
        onPressed: _vm.changing
            ? null
            : () => _vm.toggle(widget.id, stopped: stopped),
        icon: Icon(
          stopped ? Symbols.play_circle : Symbols.stop_circle,
          fill: 1,
        ),
      ),
    );
  }
}
