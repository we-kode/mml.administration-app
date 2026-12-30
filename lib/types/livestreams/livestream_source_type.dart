/// Where the audio or video of a livestream comes from.
enum LivestreamSourceType {
  /// Internet radio, Icecast, http stream or HLS pulled from an url.
  httpPull(0),

  /// Sound card or mixing desk connected to the server.
  localInput(1),

  /// Virtual sound card of the server.
  virtualInput(2),

  /// Channel of a channel server.
  channelServer(3),

  /// WebRTC source pulled with WHEP.
  webRtcPull(4),

  /// OBS, browser or encoder sending with WHIP.
  webRtcPush(5),

  /// Camera or encoder pulled with RTSP or SRT.
  rtspSrtPull(6),

  /// Encoder sending with RTMP, SRT or RTSP.
  rtspSrtRtmpPush(7),

  /// Broadcast software sending like to an Icecast server.
  icecastPush(8);

  /// Value of the type in the api.
  final int value;

  const LivestreamSourceType(this.value);

  /// Returns the type of the api [value], internet radio for unknown values.
  static LivestreamSourceType fromValue(int? value) => LivestreamSourceType
      .values
      .firstWhere((t) => t.value == value, orElse: () => httpPull);

  /// Whether encoders send to the server with credentials for sending.
  bool get isPush =>
      this == webRtcPush || this == rtspSrtRtmpPush || this == icecastPush;

  /// Whether the source is a sound card of the server.
  bool get isLocal => this == localInput || this == virtualInput;

  /// Whether the source sends only audio, so the livestream can not be a
  /// video.
  bool get isAudioOnly =>
      isLocal || this == channelServer || this == icecastPush;

  /// Whether the server connects to an url.
  bool get hasUrl => !isPush && !isLocal;

  /// Whether the source may only be connected while somebody listens.
  bool get canConnectOnDemand =>
      this == httpPull || this == webRtcPull || this == rtspSrtPull;

  /// Whether the source sends a token in a header or query parameter.
  bool get hasTokenName => this == httpPull;
}
