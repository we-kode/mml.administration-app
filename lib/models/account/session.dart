import 'package:json_annotation/json_annotation.dart';

part 'session.g.dart';

/// An active login session of the current admin on one device.
@JsonSerializable(createToJson: false)
class Session {
  /// Id of the session.
  final String id;

  /// Description of the device and app the session was created with or null,
  /// if unknown.
  final String? deviceInfo;

  /// Date when the session was created.
  @JsonKey(fromJson: DateTime.tryParse)
  final DateTime? createdAt;

  /// Date when the session was last used.
  @JsonKey(fromJson: DateTime.tryParse)
  final DateTime? lastActivity;

  /// Whether this is the session of this app instance.
  @JsonKey(defaultValue: false)
  final bool isCurrent;

  /// Initializes the session.
  Session({
    required this.id,
    this.deviceInfo,
    this.createdAt,
    this.lastActivity,
    this.isCurrent = false,
  });

  /// Converts a json object/map to the model.
  factory Session.fromJson(Map<String, dynamic> json) =>
      _$SessionFromJson(json);
}
