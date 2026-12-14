import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/wkd_status_colors.dart';
import 'package:mml_admin/types/livestream_state.dart';

/// State of a livestream as colored icon with text.
class LivestreamStateLabel extends StatelessWidget {
  /// The state to show.
  final LivestreamState state;

  /// Initializes the label.
  const LivestreamStateLabel({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final status = Theme.of(context).extension<WkdStatusColors>()!;
    final (icon, color, text) = switch (state) {
      LivestreamState.online => (
        Symbols.sensors,
        status.success,
        locales.livestreamStateOnline,
      ),
      LivestreamState.standby => (
        Symbols.mode_standby,
        status.success,
        locales.livestreamStateStandby,
      ),
      LivestreamState.connecting => (
        Symbols.sync,
        status.warning,
        locales.livestreamStateConnecting,
      ),
      LivestreamState.sourceLost => (
        Symbols.signal_disconnected,
        status.warning,
        locales.livestreamStateSourceLost,
      ),
      LivestreamState.error => (
        Symbols.error,
        colors.error,
        locales.livestreamStateError,
      ),
      LivestreamState.stopped => (
        Symbols.stop_circle,
        colors.onSurfaceVariant,
        locales.livestreamStateStopped,
      ),
      LivestreamState.offline => (
        Symbols.sensors_off,
        colors.onSurfaceVariant,
        locales.livestreamStateOffline,
      ),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(color: color)),
      ],
    );
  }
}
