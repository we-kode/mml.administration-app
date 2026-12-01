/// Usage of the filesystem a storage of the server lies on.
class StorageUsage {
  /// Name of the storage that holds the records.
  static const String records = 'Records';

  /// Name of the storage that holds the server and database data.
  static const String data = 'Data';

  /// Name of the storage.
  final String name;

  /// Size of the filesystem in bytes.
  final int totalBytes;

  /// Used bytes of the filesystem.
  final int usedBytes;

  /// Used share of the filesystem in percent.
  final double usedPercent;

  /// Initializes the model.
  StorageUsage({
    required this.name,
    required this.totalBytes,
    required this.usedBytes,
    required this.usedPercent,
  });

  /// Converts a json object/map to the model.
  factory StorageUsage.fromJson(Map<String, dynamic> json) => StorageUsage(
    name: json['name'] as String? ?? '',
    totalBytes: (json['totalBytes'] as num?)?.toInt() ?? 0,
    usedBytes: (json['usedBytes'] as num?)?.toInt() ?? 0,
    usedPercent: (json['usedPercent'] as num?)?.toDouble() ?? 0,
  );
}
