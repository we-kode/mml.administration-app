/// Admin permissions as defined by the identity service. The area of a
/// permission is the part before its last dot.
class Permissions {
  Permissions._();

  /// Permission value that grants every permission.
  static const String fullAccess = '*';

  /// Permission `records.view`.
  static const String recordsView = 'records.view';

  /// Permission `records.upload`.
  static const String recordsUpload = 'records.upload';

  /// Permission `records.edit`.
  static const String recordsEdit = 'records.edit';

  /// Permission `records.delete`.
  static const String recordsDelete = 'records.delete';

  /// Permission `records.assignGroups`.
  static const String recordsAssignGroups = 'records.assignGroups';

  /// Permission `records.lock`.
  static const String recordsLock = 'records.lock';

  /// Permission `records.sync`.
  static const String recordsSync = 'records.sync';

  /// Permission `records.backup`.
  static const String recordsBackup = 'records.backup';

  /// Permission `transcripts.view`.
  static const String transcriptsView = 'transcripts.view';

  /// Permission `transcripts.edit`.
  static const String transcriptsEdit = 'transcripts.edit';

  /// Permission `transcripts.export`.
  static const String transcriptsExport = 'transcripts.export';

  /// Permission `genres.view`.
  static const String genresView = 'genres.view';

  /// Permission `genres.create`.
  static const String genresCreate = 'genres.create';

  /// Permission `genres.edit`.
  static const String genresEdit = 'genres.edit';

  /// Permission `genres.delete`.
  static const String genresDelete = 'genres.delete';

  /// Permission `artists.view`.
  static const String artistsView = 'artists.view';

  /// Permission `artists.create`.
  static const String artistsCreate = 'artists.create';

  /// Permission `artists.edit`.
  static const String artistsEdit = 'artists.edit';

  /// Permission `artists.delete`.
  static const String artistsDelete = 'artists.delete';

  /// Permission `albums.view`.
  static const String albumsView = 'albums.view';

  /// Permission `albums.create`.
  static const String albumsCreate = 'albums.create';

  /// Permission `albums.edit`.
  static const String albumsEdit = 'albums.edit';

  /// Permission `albums.delete`.
  static const String albumsDelete = 'albums.delete';

  /// Permission `covers.view`.
  static const String coversView = 'covers.view';

  /// Permission `covers.create`.
  static const String coversCreate = 'covers.create';

  /// Permission `covers.edit`.
  static const String coversEdit = 'covers.edit';

  /// Permission `covers.delete`.
  static const String coversDelete = 'covers.delete';

  /// Permission `share.create`.
  static const String shareCreate = 'share.create';

  /// Permission `groups.view`.
  static const String groupsView = 'groups.view';

  /// Permission `groups.create`.
  static const String groupsCreate = 'groups.create';

  /// Permission `groups.edit`.
  static const String groupsEdit = 'groups.edit';

  /// Permission `groups.delete`.
  static const String groupsDelete = 'groups.delete';

  /// Permission `clients.view`.
  static const String clientsView = 'clients.view';

  /// Permission `clients.register`.
  static const String clientsRegister = 'clients.register';

  /// Permission `clients.edit`.
  static const String clientsEdit = 'clients.edit';

  /// Permission `clients.delete`.
  static const String clientsDelete = 'clients.delete';

  /// Permission `clients.assignGroups`.
  static const String clientsAssignGroups = 'clients.assignGroups';

  /// Permission `clients.statistics`.
  static const String clientsStatistics = 'clients.statistics';

  /// Permission `livestreams.view`.
  static const String livestreamsView = 'livestreams.view';

  /// Permission `livestreams.create`.
  static const String livestreamsCreate = 'livestreams.create';

  /// Permission `livestreams.edit`.
  static const String livestreamsEdit = 'livestreams.edit';

  /// Permission `livestreams.delete`.
  static const String livestreamsDelete = 'livestreams.delete';

  /// Permission `livestreams.control`.
  static const String livestreamsControl = 'livestreams.control';

  /// Permission `livestreams.credentials`.
  static const String livestreamsCredentials = 'livestreams.credentials';

  /// Permission `livestreams.assignGroups`.
  static const String livestreamsAssignGroups = 'livestreams.assignGroups';

  /// Permission `announcements.view`.
  static const String announcementsView = 'announcements.view';

  /// Permission `announcements.create`.
  static const String announcementsCreate = 'announcements.create';

  /// Permission `announcements.edit`.
  static const String announcementsEdit = 'announcements.edit';

  /// Permission `announcements.delete`.
  static const String announcementsDelete = 'announcements.delete';

  /// Permission `announcements.assignGroups`.
  static const String announcementsAssignGroups = 'announcements.assignGroups';

  /// Permission `shareRules.view`.
  static const String shareRulesView = 'shareRules.view';

  /// Permission `shareRules.create`.
  static const String shareRulesCreate = 'shareRules.create';

  /// Permission `shareRules.edit`.
  static const String shareRulesEdit = 'shareRules.edit';

  /// Permission `shareRules.delete`.
  static const String shareRulesDelete = 'shareRules.delete';

  /// Permission `statistics.view`.
  static const String statisticsView = 'statistics.view';

  /// Permission `statistics.export`.
  static const String statisticsExport = 'statistics.export';

  /// Permission `federation.peers.view`.
  static const String federationPeersView = 'federation.peers.view';

  /// Permission `federation.peers.register`.
  static const String federationPeersRegister = 'federation.peers.register';

  /// Permission `federation.peers.approve`.
  static const String federationPeersApprove = 'federation.peers.approve';

  /// Permission `federation.peers.unlink`.
  static const String federationPeersUnlink = 'federation.peers.unlink';

  /// Permission `federation.peers.address`.
  static const String federationPeersAddress = 'federation.peers.address';

  /// Permission `federation.invitations.view`.
  static const String federationInvitationsView = 'federation.invitations.view';

  /// Permission `federation.invitations.create`.
  static const String federationInvitationsCreate =
      'federation.invitations.create';

  /// Permission `federation.invitations.delete`.
  static const String federationInvitationsDelete =
      'federation.invitations.delete';

  /// Permission `federation.rules.view`.
  static const String federationRulesView = 'federation.rules.view';

  /// Permission `federation.rules.create`.
  static const String federationRulesCreate = 'federation.rules.create';

  /// Permission `federation.rules.edit`.
  static const String federationRulesEdit = 'federation.rules.edit';

  /// Permission `federation.rules.delete`.
  static const String federationRulesDelete = 'federation.rules.delete';

  /// Permission `federation.audit.view`.
  static const String federationAuditView = 'federation.audit.view';

  /// Permission `federation.audit.delete`.
  static const String federationAuditDelete = 'federation.audit.delete';

  /// Permission `ai.jobs.view`.
  static const String aiJobsView = 'ai.jobs.view';

  /// Permission `ai.jobs.start`.
  static const String aiJobsStart = 'ai.jobs.start';

  /// Permission `ai.jobs.cancel`.
  static const String aiJobsCancel = 'ai.jobs.cancel';

  /// Permission `ai.jobs.reprocess`.
  static const String aiJobsReprocess = 'ai.jobs.reprocess';

  /// Permission `ai.templates.view`.
  static const String aiTemplatesView = 'ai.templates.view';

  /// Permission `ai.templates.create`.
  static const String aiTemplatesCreate = 'ai.templates.create';

  /// Permission `ai.templates.edit`.
  static const String aiTemplatesEdit = 'ai.templates.edit';

  /// Permission `ai.templates.delete`.
  static const String aiTemplatesDelete = 'ai.templates.delete';

  /// Permission `ai.genres.view`.
  static const String aiGenresView = 'ai.genres.view';

  /// Permission `ai.genres.edit`.
  static const String aiGenresEdit = 'ai.genres.edit';

  /// Permission `settings.compression`.
  static const String settingsCompression = 'settings.compression';

  /// Permission `settings.uploadValidation`.
  static const String settingsUploadValidation = 'settings.uploadValidation';

  /// Permission `settings.share`.
  static const String settingsShare = 'settings.share';

  /// Permission `settings.ai`.
  static const String settingsAi = 'settings.ai';

  /// Permission `settings.federation`.
  static const String settingsFederation = 'settings.federation';

  /// Permission `settings.storage`.
  static const String settingsStorage = 'settings.storage';

  /// Permission `settings.backup`.
  static const String settingsBackup = 'settings.backup';

  /// Permission `settings.registration`.
  static const String settingsRegistration = 'settings.registration';

  /// Permission `settings.statistics`.
  static const String settingsStatistics = 'settings.statistics';

  /// Permission `admins.view`.
  static const String adminsView = 'admins.view';

  /// Permission `admins.create`.
  static const String adminsCreate = 'admins.create';

  /// Permission `admins.edit`.
  static const String adminsEdit = 'admins.edit';

  /// Permission `admins.delete`.
  static const String adminsDelete = 'admins.delete';

  /// Permission `admins.assignRoles`.
  static const String adminsAssignRoles = 'admins.assignRoles';

  /// Permission `admins.resetPassword`.
  static const String adminsResetPassword = 'admins.resetPassword';

  /// Permission `roles.view`.
  static const String rolesView = 'roles.view';

  /// Permission `roles.create`.
  static const String rolesCreate = 'roles.create';

  /// Permission `roles.edit`.
  static const String rolesEdit = 'roles.edit';

  /// Permission `roles.delete`.
  static const String rolesDelete = 'roles.delete';
}
