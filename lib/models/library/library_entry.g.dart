// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LibraryEntry _$LibraryEntryFromJson(Map<String, dynamic> json) => LibraryEntry(
  id: json['id'] as String,
  name: json['name'] as String,
  records: (json['records'] as num?)?.toInt() ?? 0,
  shareRules: (json['shareRules'] as num?)?.toInt() ?? 0,
  syncRules: (json['syncRules'] as num?)?.toInt() ?? 0,
  covers: (json['covers'] as num?)?.toInt() ?? 0,
  ai: json['ai'] as bool? ?? false,
  bitrate: (json['bitrate'] as num?)?.toInt(),
  uploadValidation: json['uploadValidation'] as bool? ?? false,
  isDeletable: json['isDeletable'] as bool? ?? true,
);
