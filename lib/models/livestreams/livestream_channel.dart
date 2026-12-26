import 'package:json_annotation/json_annotation.dart';

part 'livestream_channel.g.dart';

/// Channel of a channel server.
@JsonSerializable(createToJson: false)
class LivestreamChannel {
  /// Id of the channel.
  final String id;

  /// Name of the channel.
  final String name;

  /// Language of the channel or null.
  final String? language;

  /// Whether the channel sends at the moment.
  @JsonKey(defaultValue: false)
  final bool live;

  /// Initializes the channel.
  const LivestreamChannel({
    required this.id,
    required this.name,
    this.language,
    this.live = false,
  });

  /// Converts a json object/map to the model.
  factory LivestreamChannel.fromJson(Map<String, dynamic> json) =>
      _$LivestreamChannelFromJson(json);
}
