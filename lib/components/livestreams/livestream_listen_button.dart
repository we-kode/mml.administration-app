import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/livestreams/livestream_preview_controller.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Button, which lets the admin listen to or watch the livestream at the WHEP
/// [url] in real time, like the play button of a record.
class LivestreamListenButton extends StatelessWidget {
  /// Playback shared with the preview.
  final LivestreamPreviewController controller;

  /// WHEP address of the livestream.
  final Uri url;

  /// Whether the livestream sends video.
  final bool video;

  /// Initializes the button.
  const LivestreamListenButton({
    super.key,
    required this.controller,
    required this.url,
    required this.video,
  });

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (!controller.available) {
          return const SizedBox.shrink();
        }

        final playing = controller.playing;
        return IconButton(
          tooltip: playing
              ? locales.livestreamPreviewStop
              : video
              ? locales.livestreamPreviewWatch
              : locales.livestreamPreviewListen,
          onPressed: controller.connecting
              ? null
              : () => controller.toggle(url, video: video),
          icon: controller.connecting
              ? const SizedBox.square(
                  dimension: WkdSpace.s4,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  video
                      ? (playing ? Symbols.videocam_off : Symbols.videocam)
                      : (playing ? Symbols.headset_off : Symbols.headphones),
                  fill: 1,
                ),
        );
      },
    );
  }
}
