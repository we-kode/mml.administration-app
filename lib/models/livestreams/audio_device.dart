import 'package:json_annotation/json_annotation.dart';

part 'audio_device.g.dart';

/// Sound card of the server.
@JsonSerializable(createToJson: false)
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
  factory AudioDevice.fromJson(Map<String, dynamic> json) =>
      _$AudioDeviceFromJson(json);
}
