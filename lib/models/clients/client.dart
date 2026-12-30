import 'package:intl/intl.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/clients/client_avatar.dart';
import 'package:mml_admin/components/clients/client_status_line.dart';
import 'package:mml_admin/components/clients/pending_client_line.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/clients/client_status.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/types/clients/client_confirmation.dart';

part 'client.g.dart';

/// Client model that holds all information of a client.
@JsonSerializable(includeIfNull: false, explicitToJson: true)
class Client extends ModelBase {
  /// Id of the client.
  final String? clientId;

  /// Display name of the client.
  String? displayName;

  /// The device identifier of the client.
  String? deviceIdentifier;

  /// The date and time the client requested a new token.
  DateTime? lastTokenRefreshDate;

  /// List of groups the client is assigned to.
  List<Group> groups = [];

  /// Whether the client is online. Null if the server does not know the
  /// online status.
  @JsonKey(includeToJson: false)
  bool? isOnline;

  /// Whether the online client is listening to something.
  @JsonKey(includeToJson: false)
  bool? isListening;

  /// Whether an admin approved the client, or null, if the server does not
  /// know approvals.
  @JsonKey(includeToJson: false)
  bool? isApproved;

  /// How the code has to be confirmed before the approval.
  @JsonKey(includeToJson: false, fromJson: ClientConfirmation.fromValue)
  ClientConfirmation confirmation;

  /// Code to compare with the one of the device or null.
  @JsonKey(includeToJson: false)
  String? confirmationCode;

  /// Whether the app of the device is able to show the code.
  @JsonKey(includeToJson: false)
  bool showsCode;

  /// Creates a new client instance with the given values.
  Client({
    required this.clientId,
    this.displayName,
    this.deviceIdentifier,
    this.lastTokenRefreshDate,
    this.isOnline,
    this.isListening,
    this.isApproved,
    this.confirmation = ClientConfirmation.off,
    this.confirmationCode,
    this.showsCode = false,
    super.isDeletable,
    List<Group>? groups,
  }) {
    this.groups = groups ?? [];
  }

  /// Converts a json object/map to the client model.
  factory Client.fromJson(Map<String, dynamic> json) => _$ClientFromJson(json);

  /// Converts the current client model to a json object/map.
  Map<String, dynamic> toJson() => _$ClientToJson(this);

  /// Whether the client waits for the approval and receives no data.
  bool get isPending => isApproved == false;

  @override
  String getDisplayDescription() {
    return "$displayName";
  }

  @override
  String getDisplayDescriptionSuffix(BuildContext context) {
    return "$deviceIdentifier";
  }

  @override
  dynamic getIdentifier() {
    return clientId;
  }

  @override
  String? getSubtitle(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return locales.lastTokenRefresh(
      DateFormat().format(lastTokenRefreshDate!.toLocal()),
    );
  }

  @override
  Widget? getSubtitleWidget(BuildContext context) {
    if (isPending) {
      return const PendingClientLine();
    }

    return ClientStatusLine(
      clientId: clientId!,
      offlineText: getSubtitle(context)!,
    );
  }

  @override
  List<ModelBase>? getTags() {
    return groups;
  }

  @override
  Widget? getAvatar(BuildContext context) {
    var icon = deviceIdentifier!.startsWith(RegExp(r'i[p|P]hone'))
        ? Symbols.phone_iphone
        : deviceIdentifier!.startsWith(RegExp(r'i[p|P]ad'))
        ? Symbols.tablet_mac
        : Symbols.phone_android;
    return ClientAvatar(clientId: clientId!, icon: icon);
  }

  /// Returns the online status sent by the server or null, if the server does
  /// not know it.
  ClientStatus? get status => isOnline == null
      ? null
      : ClientStatus(isOnline: isOnline!, isListening: isListening == true);
}
