import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/livestreams/livestream_level_bar.dart';
import 'package:mml_admin/components/livestreams/livestream_preview_controller.dart';
import 'package:mml_admin/components/livestreams/livestream_video_player.dart';
import 'package:mml_admin/components/livestreams/video_fullscreen.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/types/livestreams/whep_failure.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Shows the loudness of a livestream over the full width, while it is
/// [online], below it why listening failed and the video with its controls,
/// once it was played.
class LivestreamPreview extends StatelessWidget {
  /// Id of the livestream.
  final String id;

  /// Playback shared with the listen button.
  final LivestreamPreviewController controller;

  /// Whether the livestream sends video.
  final bool video;

  /// Whether the source of the livestream sends, so its loudness is measured.
  final bool online;

  /// WHEP address of the livestream, which the video plays again; the video
  /// is not shown without it.
  final Uri? url;

  /// Initializes the preview.
  const LivestreamPreview({
    super.key,
    required this.id,
    required this.controller,
    required this.video,
    required this.online,
    this.url,
  });

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final error = Theme.of(context).colorScheme.error;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (online) LivestreamLevelBar(id: id, width: double.infinity),
          if (!controller.available)
            Padding(
              padding: const EdgeInsets.only(top: WkdSpace.s2),
              child: Text(locales.livestreamPreviewUnavailable),
            ),
          if (controller.failure != null)
            Padding(
              padding: const EdgeInsets.only(top: WkdSpace.s2),
              child: Text(switch (controller.failure!) {
                WhepFailure.offline => locales.livestreamPreviewOffline,
                WhepFailure.unauthorized => locales.forbidden,
                WhepFailure.network => locales.livestreamPreviewFailed,
              }, style: TextStyle(color: error)),
            ),
          if (video && controller.player != null && url != null)
            Padding(
              padding: const EdgeInsets.only(top: WkdSpace.s2),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: LivestreamVideoPlayer(
                  controller: controller,
                  url: url!,
                  onFullscreen: () =>
                      VideoFullscreen.show(context, controller, url!),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
