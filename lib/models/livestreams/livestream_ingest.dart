import 'package:json_annotation/json_annotation.dart';

part 'livestream_ingest.g.dart';

/// Ways, on which encoders send to livestreams of the server.
@JsonSerializable(createToJson: false)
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

  /// Returns the address for RTMP of the livestream [id] at the [host] with
  /// the [password] or null, if RTMP is switched off.
  String? rtmpAddress(String host, String id, String password) => rtmp == null
      ? null
      : 'rtmp://$host:$rtmp/ingest/$id?user=source&pass=$password';

  /// Returns the address for SRT of the livestream [id] at the [host] with
  /// the [password] or null, if SRT is switched off.
  String? srtAddress(String host, String id, String password) => srt == null
      ? null
      : 'srt://$host:$srt?streamid=publish:ingest/$id:source:$password';

  /// Converts a json object/map to the model.
  factory LivestreamIngest.fromJson(Map<String, dynamic> json) =>
      _$LivestreamIngestFromJson(json);
}
