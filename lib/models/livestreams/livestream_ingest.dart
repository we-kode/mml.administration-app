/// Ways, on which encoders send to livestreams of the server.
class LivestreamIngest {
  /// Path for WHIP, {id} is the id of the livestream.
  final String whip;

  /// Path for sending like to Icecast, {id} is the id of the livestream.
  final String icecast;

  /// Port for RTMP or null, if RTMP is switched off.
  final int? rtmp;

  /// Port for SRT or null, if SRT is switched off.
  final int? srt;

  /// Initializes the ways.
  const LivestreamIngest({
    required this.whip,
    required this.icecast,
    this.rtmp,
    this.srt,
  });

  /// Converts a json object/map to the model.
  factory LivestreamIngest.fromJson(Map<String, dynamic> json) =>
      LivestreamIngest(
        whip: json['whip'] as String,
        icecast: json['icecast'] as String,
        rtmp: (json['rtmp'] as num?)?.toInt(),
        srt: (json['srt'] as num?)?.toInt(),
      );
}
