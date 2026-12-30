import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/types/ai/ai_section.dart';
import 'package:mml_admin/types/common/navigation_area.dart';
import 'package:mml_admin/view_models/announcements/overview.dart';
import 'package:mml_admin/view_models/clients/overview.dart';
import 'package:mml_admin/view_models/federation/overview.dart';
import 'package:mml_admin/view_models/groups/overview.dart';
import 'package:mml_admin/view_models/livestreams/overview.dart';
import 'package:mml_admin/view_models/roles/overview.dart';
import 'package:mml_admin/view_models/settings/settings.dart';
import 'package:mml_admin/view_models/share/overview.dart';
import 'package:mml_admin/view_models/statistics/statistics.dart';
import 'package:mml_admin/view_models/upload/upload.dart';
import 'package:mml_admin/view_models/users/overview.dart';

/// Names and icons of the pages in the navigation.
extension PageLabels on AppLocalizations {
  /// Name of a main area.
  String area(NavigationArea area) => switch (area) {
    NavigationArea.library => navLibrary,
    NavigationArea.listeners => navListeners,
    NavigationArea.administration => navAdministration,
    NavigationArea.operations => navOperations,
  };

  /// Name and icon of a section of the AI page.
  (String, IconData) aiSection(AiSection section) => switch (section) {
    AiSection.genres => (aiGenres, Symbols.genres),
    AiSection.jobs => (aiJobs, Symbols.pending_actions),
    AiSection.templates => (aiTemplates, Symbols.description),
  };

  /// Name and icon of a section of the synchronization page.
  (String, IconData) syncSection(SyncSection section) => switch (section) {
    SyncSection.invitations => (invitations, Symbols.key),
    SyncSection.peers => (peers, Symbols.hub),
    SyncSection.rules => (rules, Symbols.rule),
    SyncSection.audit => (audit, Symbols.history),
  };

  /// Name and icon of the page of the [route].
  (String, IconData) page(String route) => switch (route) {
    _ when route == UploadViewModel.route => (uploadNavigation, Symbols.upload),
    _ when route == LiveStreamsViewModel.route => (
      livestreams,
      Symbols.sensors,
    ),
    _ when route == ClientsViewModel.route => (
      devices,
      Symbols.phone_android_rounded,
    ),
    _ when route == GroupsOverviewViewModel.route => (
      groups,
      Symbols.vibration,
    ),
    _ when route == UsersOverviewViewModel.route => (
      adminUsers,
      Symbols.person,
    ),
    _ when route == RolesOverviewViewModel.route => (roles, Symbols.groups),
    _ when route == ShareRulesViewModel.route => (share, Symbols.share),
    _ when route == AnnouncementsViewModel.route => (
      announcements,
      Symbols.campaign,
    ),
    _ when route == StatisticsViewModel.route => (
      statistics,
      Symbols.monitoring,
    ),
    _ when route == SettingsViewModel.route => (settings, Symbols.settings),
    _ => (records, Symbols.music_note),
  };
}
