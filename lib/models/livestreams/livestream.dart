import 'package:json_annotation/json_annotation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/services/livestreams/livestreams.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/components/livestreams/livestream_level_ring.dart';
import 'package:mml_admin/components/livestreams/livestream_live_builder.dart';
import 'package:mml_admin/components/livestreams/livestream_state_label.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/models/livestreams/livestream_secret.dart';
import 'package:mml_admin/models/livestreams/livestream_source.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/types/livestreams/livestream_source_type.dart';
import 'package:mml_admin/types/livestreams/livestream_state.dart';

part 'livestream.g.dart';

/// Livestream model that holds all information of a livestream.
@JsonSerializable(includeIfNull: false, explicitToJson: true)
class Livestream extends ModelBase {
  /// Id of the livestream.
  final String? recordId;

  /// Name to be displayed.
  String? title;

  /// Where the audio or video comes from. Null in lists, which do not load
  /// the source, so saving keeps it.
  @JsonKey(fromJson: _typeFromJson, toJson: _typeToJson)
  LivestreamSourceType? sourceType;

  /// Settings of the source without credentials. Null in lists.
  LivestreamSource? source;

  /// New credentials of the source, which are only sent and never loaded.
  @JsonKey(includeFromJson: false, includeToJson: true)
  LivestreamSecret? secret;

  /// Whether the stored credentials of the source are removed on save.
  @JsonKey(includeFromJson: false, includeToJson: true)
  bool removeSecret = false;

  /// Whether the livestream sends audio only (0) or video with audio (1).
  int? kind;

  /// Whether the server stores credentials of the source.
  @JsonKey(includeToJson: false)
  bool hasSecret;

  /// Whether credentials for sending to the livestream exist.
  @JsonKey(includeToJson: false)
  bool hasPushSecret;

  /// Whether the livestream is started.
  @JsonKey(includeToJson: false)
  bool enabled;

  /// Whether the livestream was migrated and its credentials have to be
  /// entered again.
  @JsonKey(includeToJson: false)
  bool migrated;

  /// Current state of the livestream.
  @JsonKey(fromJson: LivestreamState.fromValue, includeToJson: false)
  LivestreamState state;

  /// Number of connected listeners.
  @JsonKey(includeToJson: false)
  int listeners;

  /// Number of listeners, who play with HLS instead of WebRTC.
  @JsonKey(includeToJson: false)
  int fallbackListeners;

  /// Restarts of the connection to the source today.
  @JsonKey(includeToJson: false)
  int restarts;

  /// Last error of the connection to the source.
  @JsonKey(includeToJson: false)
  String? lastError;

  /// List of groups associated with this livestream.
  List<Group> groups = [];

  /// Initializes the model.
  Livestream({
    this.recordId,
    this.title,
    this.sourceType,
    this.source,
    this.kind,
    this.hasSecret = false,
    this.hasPushSecret = false,
    this.enabled = true,
    this.migrated = false,
    this.state = LivestreamState.offline,
    this.listeners = 0,
    this.fallbackListeners = 0,
    this.restarts = 0,
    this.lastError,
    List<Group>? groups,
    super.isDeletable,
  }) {
    this.groups = groups ?? [];
  }

  /// Converts a json object/map to the model.
  factory Livestream.fromJson(Map<String, dynamic> json) =>
      _$LivestreamFromJson(json);

  /// Converts the current record model to a json object/map.
  Map<String, dynamic> toJson() => _$LivestreamToJson(this);

  static LivestreamSourceType? _typeFromJson(int? value) =>
      value == null ? null : LivestreamSourceType.fromValue(value);

  static int? _typeToJson(LivestreamSourceType? type) => type?.value;

  @override
  String getDisplayDescription() {
    return title ?? "";
  }

  @override
  String? getSubtitle(BuildContext context) {
    return '';
  }

  @override
  Widget? getAvatar(BuildContext context) {
    return LivestreamLiveBuilder(
      livestream: this,
      builder: (context) => LivestreamLevelRing(
        id: recordId!,
        live: state.isLive,
        video: kind == 1,
      ),
    );
  }

  @override
  Widget? getSubtitleWidget(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return LivestreamLiveBuilder(
      livestream: this,
      builder: (context) {
        final kindLabel = kind == 1
            ? locales.livestreamVideo
            : locales.livestreamAudio;
        final text = state.isLive
            ? '$kindLabel · ${locales.livestreamListening(listeners)}'
            : kindLabel;
        return Tooltip(
          message: locales.livestreamListenersInfo(
            listeners,
            fallbackListeners,
          ),
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget? getMetadataWidget(BuildContext context) {
    return LivestreamLiveBuilder(
      livestream: this,
      builder: (context) => LivestreamStateLabel(state: state, pill: true),
    );
  }

  @override
  bool get framedAvatar => false;

  @override
  List<(IconData, String, VoidCallback)> getItemActions(BuildContext context) {
    if (!PermissionService.getInstance().can([
      Permissions.livestreamsControl,
    ])) {
      return const [];
    }

    final locales = AppLocalizations.of(context)!;
    final stopped = state == LivestreamState.stopped;
    return [
      (
        stopped ? Symbols.play_circle : Symbols.stop_circle,
        stopped ? locales.livestreamStart : locales.livestreamStop,
        () => LivestreamService.getInstance()
            .startOrStop(recordId!, stopped: stopped)
            .ignore(),
      ),
    ];
  }

  @override
  getIdentifier() {
    return recordId ?? "";
  }

  @override
  List<ModelBase>? getTags() {
    return groups;
  }
}
