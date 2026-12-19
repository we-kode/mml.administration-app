import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/types/permissions.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/livestreams/livestreams.dart';
import 'package:mml_admin/types/livestream_state.dart';

/// Starts a stopped livestream or stops a started one. The new state arrives
/// over the livestream hub.
class LivestreamStartButton extends StatefulWidget {
  /// Id of the livestream.
  final String id;

  /// Current state of the livestream.
  final LivestreamState state;

  /// Whether the button is small, e.g. in lists, otherwise outlined.
  final bool compact;

  /// Initializes the button.
  const LivestreamStartButton({
    super.key,
    required this.id,
    required this.state,
    this.compact = true,
  });

  @override
  State<LivestreamStartButton> createState() => _LivestreamStartButtonState();
}

class _LivestreamStartButtonState extends State<LivestreamStartButton> {
  bool _changing = false;

  Future<void> _toggle() async {
    final service = LivestreamService.getInstance();
    setState(() => _changing = true);
    try {
      if (widget.state == LivestreamState.stopped) {
        await service.start(widget.id);
      } else {
        await service.stop(widget.id);
      }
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
    final label = stopped ? locales.livestreamStart : locales.livestreamStop;
    final icon = Icon(stopped ? Symbols.play_arrow : Symbols.stop);
    if (!widget.compact) {
      return IconButton.outlined(
        tooltip: label,
        onPressed: _changing ? null : _toggle,
        icon: icon,
      );
    }

    return IconButton(
      tooltip: label,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 32, height: 28),
      iconSize: 20,
      onPressed: _changing ? null : _toggle,
      icon: icon,
    );
  }
}
