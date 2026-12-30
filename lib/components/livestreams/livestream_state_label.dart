import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/list_pill.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_status_colors.dart';
import 'package:mml_admin/types/livestreams/livestream_state.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// State of a livestream as colored icon with text.
class LivestreamStateLabel extends StatelessWidget {
  /// The state to show.
  final LivestreamState state;

  /// Whether the source sends to MML, so a livestream, which is not live,
  /// waits for its sender, e.g. OBS.
  final bool push;

  /// Whether the state is shown as small pill, e.g. in lists. A live state
  /// is then a filled "LIVE" pill.
  final bool pill;

  /// Initializes the label.
  const LivestreamStateLabel({
    super.key,
    required this.state,
    this.push = false,
    this.pill = false,
  });

  /// Whether a livestream in [state] waits for its sender, if its source
  /// sends to MML.
  static bool waitsForSender(LivestreamState state) =>
      state == LivestreamState.connecting || state == LivestreamState.offline;

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final status = Theme.of(context).extension<WkdStatusColors>()!;
    final (icon, color, text) = switch (state) {
      _ when push && waitsForSender(state) => (
        Symbols.hourglass_top,
        status.warning,
        locales.livestreamStateWaitingForSender,
      ),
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
    if (pill) {
      return _pill(context, icon, color, text);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: WkdSpace.s4, color: color),
        const SizedBox(width: WkdSpace.s1),
        Flexible(
          child: Text(
            text,
            style: TextStyle(color: color),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _pill(BuildContext context, IconData icon, Color color, String text) {
    final status = Theme.of(context).extension<WkdStatusColors>()!;
    return state == LivestreamState.online
        ? ListPill(
            text: '● ${AppLocalizations.of(context)!.livestreamLiveBadge}',
            color: status.success,
            textColor: status.onSuccess,
            strong: true,
          )
        : ListPill(
            text: text,
            icon: Icon(icon, size: WkdSpace.s4, color: color),
          );
  }
}
