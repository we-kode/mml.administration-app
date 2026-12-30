import 'package:json_annotation/json_annotation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/library/library_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';

part 'library_entry.g.dart';

/// A genre, artist or album of the catalog with the number of its usages.
@JsonSerializable(createToJson: false)
class LibraryEntry extends ModelBase {
  /// Id of the entry.
  final String id;

  /// Name of the entry.
  final String name;

  /// Number of records with the entry.
  final int records;

  /// Number of share rules with the entry.
  final int shareRules;

  /// Number of synchronization rules with the entry.
  final int syncRules;

  /// Number of covers, which are the default of the entry.
  final int covers;

  /// Whether the AI processing of a genre is configured.
  final bool ai;

  /// The compression rate of a genre or null.
  final int? bitrate;

  /// Whether the validation of uploads accepts the entry.
  final bool uploadValidation;

  /// Initializes the model.
  LibraryEntry({
    required this.id,
    required this.name,
    this.records = 0,
    this.shareRules = 0,
    this.syncRules = 0,
    this.covers = 0,
    this.ai = false,
    this.bitrate,
    this.uploadValidation = false,
    super.isDeletable,
  });

  /// Converts a json object/map to the model.
  factory LibraryEntry.fromJson(Map<String, dynamic> json) =>
      _$LibraryEntryFromJson(json);

  @override
  bool get isSelectable => true;

  @override
  String getDisplayDescription() => name;

  @override
  dynamic getIdentifier() => id;

  @override
  String? getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.entryUsage(this);

  @override
  String? getUndeletableReason(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return isDeletable ? null : locales.stillUsed(locales.entryUsage(this));
  }
}
