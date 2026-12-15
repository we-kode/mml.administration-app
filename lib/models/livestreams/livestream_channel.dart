/// Channel of a channel server.
class LivestreamChannel {
  /// Id of the channel.
  final String id;

  /// Name of the channel.
  final String name;

  /// Language of the channel or null.
  final String? language;

  /// Whether the channel sends at the moment.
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
      LivestreamChannel(
        id: json['id'] as String,
        name: json['name'] as String,
        language: json['language'] as String?,
        live: json['live'] == true,
      );
}
