import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/types/permissions.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/livestreams/livestreams.dart';
import 'package:mml_admin/types/livestream_state.dart';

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
  bool _changing = false;

  Future<void> _toggle() async {
    setState(() => _changing = true);
    try {
      await LivestreamService.getInstance().startOrStop(
        widget.id,
        stopped: widget.state == LivestreamState.stopped,
      );
    } catch (_) {
      // The api service shows the error.
    } finally {
      if (mounted) {
        setState(() => _changing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!PermissionService.getInstance().can([
      Permissions.livestreamsControl,
    ])) {
      return const SizedBox.shrink();
    }

    final locales = AppLocalizations.of(context)!;
    final stopped = widget.state == LivestreamState.stopped;
    return IconButton(
      tooltip: stopped ? locales.livestreamStart : locales.livestreamStop,
      onPressed: _changing ? null : _toggle,
      icon: Icon(stopped ? Symbols.play_circle : Symbols.stop_circle, fill: 1),
    );
  }
}
