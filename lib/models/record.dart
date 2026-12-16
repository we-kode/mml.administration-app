import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/components/shimmer_cover.dart';
import 'package:mml_admin/components/transfer_indicator.dart';
import 'package:mml_admin/extensions/datetime.dart';
import 'package:mml_admin/extensions/flag.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/manager/image_cache_manager.dart';
import 'package:mml_admin/models/federation/record_sync_state.dart';
import 'package:mml_admin/models/federation/sync_direction.dart';
import 'package:mml_admin/models/group.dart';
import 'package:mml_admin/models/id3_tag_filter.dart';
import 'package:mml_admin/models/model_base.dart';
import 'package:mml_admin/models/subfilter.dart';

part 'record.g.dart';

/// Record model that holds all information of a record.
@JsonSerializable(includeIfNull: false, explicitToJson: true)
class Record extends ModelBase {
  /// Id of the client.
  final String? recordId;

  /// Title of the record.
  String? title;

  /// Track number of the record.
  int? trackNumber;

  /// The date the record was created..
  DateTime? date;

  /// The duration of the record in milliseconds.
  double duration;

  /// The artists or null if no one provided.
  String? artist;

  /// Genre of the record or null if no one provided.
  String? genre;

  /// Album of the record or null if no one provided.
  String? album;

  /// Id of the album or null if no one provided or the server does not send it.
  @JsonKey(includeToJson: false)
  String? albumId;

  /// Language of the record or null if no one provided.
  String? language;

  /// The bitrate in kbit/s of the record.
  int? bitrate;

  /// The file name of the cover image of the record. It is managed by the
  /// server and not sent on updates. Servers without synchronization send the
  /// base64 encoded image instead, see [isLegacy].
  @JsonKey(includeToJson: false)
  String? cover;

  /// The owner of the record or null if the server does not support the
  /// synchronization.
  String? ownerInstance;

  /// The synchronization state with partner instances, see
  /// [RecordSyncState]. Only set in lists of records.
  @JsonKey(includeToJson: false)
  int syncState;

  /// Indicates whether the record is locked for some operations on records..
  bool? locked;

  /// Whether the record has a transcript. Servers without AI processing do
  /// not send it.
  @JsonKey(includeToJson: false)
  bool hasTranscript;

  /// List of groups the client is assigned to.
  List<Group> groups = [];

  /// Creates a new record instance with the given values.
  Record({
    required this.recordId,
    this.ownerInstance,
    this.title,
    this.trackNumber,
    this.date,
    this.duration = 0,
    this.album,
    this.albumId,
    this.artist,
    this.genre,
    this.language,
    this.bitrate,
    this.cover,
    this.locked,
    super.isDeletable,
    List<Group>? groups,
    this.syncState = RecordSyncState.none,
    this.hasTranscript = false,
  }) {
    this.groups = groups ?? [];
  }

  /// Converts a json object/map to the record model.
  factory Record.fromJson(Map<String, dynamic> json) => _$RecordFromJson(json);

  /// Converts the current record model to a json object/map. Servers without
  /// synchronization replace the cover with the sent one, so it is kept.
  Map<String, dynamic> toJson() => {
    ..._$RecordToJson(this),
    if (isLegacy && cover != null) 'cover': cover,
  };

  /// Whether the record was loaded from a server without synchronization.
  bool get isLegacy => ownerInstance == null;

  @override
  String getDisplayDescription() {
    final tn = trackNumber != null ? '$trackNumber - ' : '';
    return "$tn$title";
  }

  @override
  dynamic getIdentifier() {
    return recordId;
  }

  @override
  String? getSubtitle(BuildContext context) {
    return artist ?? AppLocalizations.of(context)!.unknown;
  }

  @override
  String? getSubtitleNote(BuildContext context) {
    return syncState == RecordSyncState.received
        ? AppLocalizations.of(context)!.receivedFrom(ownerInstance ?? '')
        : null;
  }

  @override
  String? getMetadata(BuildContext context) {
    int seconds = ((duration / 1000) % 60).toInt();
    int minutes = ((duration / (1000 * 60)) % 60).toInt();
    int hours = ((duration / (1000 * 60 * 60)) % 24).toInt();
    return "${_valueString(hours)}:${_valueString(minutes)}:${_valueString(seconds)}";
  }

  @override
  String? getSubMetadata(BuildContext context) {
    var g = genre ?? '';

    var lang = '';
    if (language != null) {
      lang = "${language?.asFlag().join(' ')}";
    }

    return "$g${lang.isEmpty ? '' : ' '}$lang";
  }

  @override
  List<ModelBase>? getTags() {
    return groups;
  }

  @override
  String? getGroup(BuildContext context) {
    final suffix = album?.isNotEmpty ?? false ? ': $album' : '';
    return '${DateFormat.yMd().format(date!)} - ${date!.weekdayName()}$suffix';
  }

  @override
  Subfilter? getGroupFilter() {
    final hasAlbum = album?.isNotEmpty ?? false;
    if (date == null || (hasAlbum && albumId == null)) {
      return null;
    }

    final day = DateTime.utc(date!.year, date!.month, date!.day);
    return ID3TagFilter(
      albums: hasAlbum ? [albumId!] : null,
      startDate: day,
      endDate: day,
    );
  }

  @override
  String? getDisplayDescriptionSuffix(BuildContext context) {
    return bitrate != null ? "$bitrate kbit/s" : null;
  }

  @override
  Widget? getAvatar(BuildContext context) {
    if (cover != null && cover!.isNotEmpty) {
      if (isLegacy) {
        try {
          return Image.memory(
            base64.decode(cover!),
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Symbols.music_note_2),
          );
        } on FormatException {
          return const Icon(Symbols.music_note_2);
        }
      }

      return CachedNetworkImage(
        cacheKey: cover,
        imageUrl: cover!,
        placeholder: (context, url) => const ShimmerCover(),
        errorWidget: (context, url, error) => const Icon(Symbols.music_note_2),
        cacheManager: ImageCacheManager(),
      );
    }
    return const Icon(Symbols.music_note);
  }

  @override
  Widget? getSecureState(BuildContext context) {
    var isLocked = locked ?? false;
    var syncIcon = _syncIcon(context);
    if (!isLocked && syncIcon == null) {
      return null;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ?syncIcon,
        if (isLocked)
          Icon(
            Symbols.block,
            size: 10,
            color: Theme.of(context).colorScheme.error,
          ),
      ],
    );
  }

  /// Returns the icon of the synchronization state or null for records,
  /// which are not synchronized.
  Widget? _syncIcon(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var colors = Theme.of(context).colorScheme;
    var (icon, color, message) = switch (syncState) {
      RecordSyncState.received => (
        SyncDirection.icon(SyncDirection.incoming),
        colors.secondary,
        locales.receivedFrom(ownerInstance ?? ''),
      ),
      RecordSyncState.sent => (
        SyncDirection.icon(SyncDirection.outgoing),
        colors.primary,
        locales.syncStateSent,
      ),
      RecordSyncState.problem => (
        Symbols.sync_problem,
        colors.error,
        locales.syncStateProblem,
      ),
      RecordSyncState.pending => (
        Symbols.sync,
        colors.primary,
        locales.syncStatePending,
      ),
      _ => (null, null, null),
    };
    if (icon == null) {
      return null;
    }

    if (syncState == RecordSyncState.pending) {
      return TransferIndicator(
        record: this,
        message: message!,
        icon: icon,
        stateIcon: _syncIcon,
      );
    }

    return Tooltip(
      message: message,
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }

  /// Adds a 0 before [value] if [value] is smaller than ten.
  String _valueString(int value) {
    return value < 10 ? "0$value" : "$value";
  }
}
