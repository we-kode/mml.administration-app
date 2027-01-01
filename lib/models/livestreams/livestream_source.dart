import 'package:json_annotation/json_annotation.dart';

part 'livestream_source.g.dart';

/// Settings of the source of a livestream without credentials.
@JsonSerializable(includeIfNull: false)
class LivestreamSource {
  /// Address of a pulled source or the base address of a channel server.
  String? url;

  /// Name of the sound card of the server, e.g. hw:1,0.
  String? device;

  /// Inputs of the sound card starting with 1. One input is mono, two are
  /// stereo.
  List<int>? inputs;

  /// Id of the channel of a channel server.
  String? channel;

  /// Name of the http header, which carries the token.
  String? headerName;

  /// Name of the query parameter, which carries the token.
  String? queryName;

  /// Whether the source is only connected while somebody listens.
  bool onDemand;

  /// Initializes the source.
  LivestreamSource({
    this.url,
    this.device,
    this.inputs,
    this.channel,
    this.headerName,
    this.queryName,
    this.onDemand = false,
  });

  /// Converts a json object/map to the model.
  factory LivestreamSource.fromJson(Map<String, dynamic> json) =>
      _$LivestreamSourceFromJson(json);

  /// Converts the model to a json object/map.
  Map<String, dynamic> toJson() => _$LivestreamSourceToJson(this);
}
