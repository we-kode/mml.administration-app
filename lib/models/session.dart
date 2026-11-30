/// An active login session of the current admin on one device.
class Session {
  /// Id of the session.
  final String id;

  /// Description of the device and app the session was created with or null,
  /// if unknown.
  final String? deviceInfo;

  /// Date when the session was created.
  final DateTime? createdAt;

  /// Date when the session was last used.
  final DateTime? lastActivity;

  /// Whether this is the session of this app instance.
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
  factory Session.fromJson(Map<String, dynamic> json) => Session(
    id: json['id'] as String,
    deviceInfo: json['deviceInfo'] as String?,
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    lastActivity: DateTime.tryParse(json['lastActivity'] as String? ?? ''),
    isCurrent: json['isCurrent'] as bool? ?? false,
  );
}
