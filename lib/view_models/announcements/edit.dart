import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/view_models/common/backend_errors.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/announcements/announcement.dart';
import 'package:mml_admin/models/clients/client.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/announcements/announcements.dart';
import 'package:mml_admin/services/clients/clients.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/services/groups/group.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// View model of the dialog to create or edit an announcement.
class AnnouncementEditViewModel extends ChangeNotifier
    with DisposableNotifier, BackendErrors {
  /// [AnnouncementService] used to load and store the announcement.
  final AnnouncementService _service = AnnouncementService.getInstance();

  /// Key of the edit form.
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// Current build context.
  late BuildContext _context;

  /// Locales of the application.
  late AppLocalizations locales;

  /// The announcement to be created or edited.
  late Announcement announcement;

  /// Flag that indicates whether the announcement is successful loaded.
  bool loadedSuccessfully = false;

  /// Whether the announcement is only valid in a period.
  bool get hasPeriod =>
      announcement.validFrom != null || announcement.validTo != null;

  /// Whether the admin may change the content of the announcement.
  bool get canEdit => _can(
    announcement.notificationId == null
        ? Permissions.announcementsCreate
        : Permissions.announcementsEdit,
  );

  /// Whether the admin may change the groups the announcement is shown to.
  bool get canAssign => _can(Permissions.announcementsAssignGroups);

  /// Whether the admin may select single clients, which needs their list.
  bool get canSelectClients => canAssign && _can(Permissions.clientsView);

  bool _can(String permission) =>
      PermissionService.getInstance().can([permission]);

  /// Loads the announcement with the given [id] or creates a new one.
  Future<bool> init(BuildContext context, String? id) async {
    locales = AppLocalizations.of(context)!;
    _context = context;

    return loadForm(context, () async {
      announcement = id == null
          ? Announcement()
          : await _service.getAnnouncement(id);
      loadedSuccessfully = true;
      notifyListeners();
    });
  }

  /// Loads all registered clients the announcement can be shown to.
  Future<ModelList> getClients() async {
    // The client list of the identity service does not support loading all
    // clients at once, so they are loaded page by page.
    final clients = <Client>[];
    ModelList page;
    do {
      page = await ClientService.getInstance().getClients(
        null,
        clients.length,
        _clientsTake,
        null,
      );
      clients.addAll(page.whereType<Client>());
    } while (clients.length < page.totalCount &&
        page.whereType<Client>().isNotEmpty);
    return ModelList(clients, 0, clients.length);
  }

  /// The clients the announcement is shown to.
  List<Client> get selectedClients => [
    for (var id in announcement.clientIds) Client(clientId: id),
  ];

  /// Sets the [clients] the announcement is shown to.
  void setClients(List<ModelBase> clients) {
    announcement.clientIds = [
      for (var client in clients) client.getIdentifier() as String,
    ];
  }

  /// Validates the [title] of the announcement.
  String? validateTitle(String? title) {
    return (title ?? '').trim().isNotEmpty ? null : locales.invalidTitle;
  }

  /// Validates the [message] of the announcement.
  String? validateMessage(String? message) {
    return (message ?? '').trim().isNotEmpty ? null : locales.invalidMessage;
  }

  /// Validates that the end of the period is after its start.
  String? validatePeriod() {
    var from = announcement.validFrom;
    var to = announcement.validTo;
    return from != null && to != null && !to.isAfter(from)
        ? locales.invalidPeriod
        : null;
  }

  /// Sets the [severity] of the announcement.
  void setSeverity(int severity) {
    announcement.severity = severity;
    notifyListeners();
  }

  /// Limits the validity to a period starting now for one day or removes the
  /// period, so the announcement is valid until it is deleted.
  void setHasPeriod(bool value) {
    var now = DateTime.now();
    announcement.validFrom = value ? now : null;
    announcement.validTo = value ? now.add(const Duration(days: 1)) : null;
    notifyListeners();
  }

  /// Sets the start of the period.
  void setValidFrom(DateTime? value) {
    announcement.validFrom = value;
    notifyListeners();
  }

  /// Sets the end of the period.
  void setValidTo(DateTime? value) {
    announcement.validTo = value;
    notifyListeners();
  }

  /// Loads all groups from the server.
  Future<ModelList> getGroups() {
    return GroupService.getInstance().getMediaGroups(null, 0, -1);
  }

  /// Saves the announcement and closes the dialog.
  Future<void> save() async {
    var nav = Navigator.of(_context);
    if (loadedSuccessfully &&
        validatePeriod() == null &&
        await saveForm(formKey, () => _service.update(announcement))) {
      nav.pop(true);
    }
  }
}

/// Number of clients loaded per request.
const int _clientsTake = 100;
