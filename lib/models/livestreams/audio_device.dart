/// Sound card of the server.
class AudioDevice {
  /// Name of the device, e.g. hw:1,0.
  final String device;

  /// Display name of the device.
  final String name;

  /// Number of inputs or null, if unknown.
  final int? channels;

  /// Initializes the device.
  const AudioDevice({required this.device, required this.name, this.channels});

  /// Converts a json object/map to the model.
  factory AudioDevice.fromJson(Map<String, dynamic> json) => AudioDevice(
    device: json['device'] as String,
    name: json['name'] as String,
    channels: (json['channels'] as num?)?.toInt(),
  );
}
