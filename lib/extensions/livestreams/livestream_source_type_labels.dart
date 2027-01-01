import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/types/livestreams/livestream_source_type.dart';

/// Translated name, help and expected delay of the livestream source types.
extension LivestreamSourceTypeLabels on LivestreamSourceType {
  /// Returns the name of the type.
  String label(AppLocalizations l) => switch (this) {
    LivestreamSourceType.httpPull => l.livestreamTypeHttpPull,
    LivestreamSourceType.localInput => l.livestreamTypeLocalInput,
    LivestreamSourceType.virtualInput => l.livestreamTypeVirtualInput,
    LivestreamSourceType.channelServer => l.livestreamTypeChannelServer,
    LivestreamSourceType.webRtcPull => l.livestreamTypeWebRtcPull,
    LivestreamSourceType.webRtcPush => l.livestreamTypeWebRtcPush,
    LivestreamSourceType.rtspSrtPull => l.livestreamTypeRtspSrtPull,
    LivestreamSourceType.rtspSrtRtmpPush => l.livestreamTypeRtspSrtRtmpPush,
    LivestreamSourceType.icecastPush => l.livestreamTypeIcecastPush,
  };

  /// Returns what the type is for and what is needed.
  String help(AppLocalizations l) => switch (this) {
    LivestreamSourceType.httpPull => l.livestreamHelpHttpPull,
    LivestreamSourceType.localInput => l.livestreamHelpLocalInput,
    LivestreamSourceType.virtualInput => l.livestreamHelpVirtualInput,
    LivestreamSourceType.channelServer => l.livestreamHelpChannelServer,
    LivestreamSourceType.webRtcPull => l.livestreamHelpWebRtcPull,
    LivestreamSourceType.webRtcPush => l.livestreamHelpWebRtcPush,
    LivestreamSourceType.rtspSrtPull => l.livestreamHelpRtspSrtPull,
    LivestreamSourceType.rtspSrtRtmpPush => l.livestreamHelpRtspSrtRtmpPush,
    LivestreamSourceType.icecastPush => l.livestreamHelpIcecastPush,
  };

  /// Returns the expected delay of the type as sentence.
  String delay(AppLocalizations l) => switch (this) {
    LivestreamSourceType.httpPull => l.livestreamDelaySource,
    LivestreamSourceType.rtspSrtPull => l.livestreamDelayOneSecond,
    LivestreamSourceType.rtspSrtRtmpPush => l.livestreamDelayBelowOneSecond,
    LivestreamSourceType.icecastPush => l.livestreamDelayAboutOneSecond,
    _ => l.livestreamDelayInstant,
  };
}
