// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'admin_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'My Media Lib Administration';

  @override
  String get serverName => 'Servername (domain:port)';

  @override
  String get serverNameUnchanged => 'Servername (domain:port) (unchanged)';

  @override
  String get invalidServerName => 'A valid server name must be specified!';

  @override
  String get login => 'Login';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get passwordUnchanged => 'Password (unchanged)';

  @override
  String get clientId => 'Client-ID';

  @override
  String get clientIdUnchanged => 'Client-ID (unchanged)';

  @override
  String get appKey => 'App-Key';

  @override
  String get appKeyUnchanged => 'App-Key (unchanged)';

  @override
  String get invalidClientId => 'A valid Client-ID must be specified!';

  @override
  String get invalidAppKey => 'An valid App-Key must be specified!';

  @override
  String get invalidUsername => 'Please enter your username!';

  @override
  String get invalidPassword => 'Please enter your password!';

  @override
  String get badCertificate => 'An certificate error occurred!';

  @override
  String unexpectedError(String message) {
    return 'An unexpected error occurred: $message';
  }

  @override
  String get forbidden =>
      'You have not the necessary rights, to execute this action!';

  @override
  String get incorrectCredentials => 'Login failed!';

  @override
  String get tooManyLogins =>
      'Too many login attempts. Wait a moment and try again.';

  @override
  String get approveClient => 'Approve';

  @override
  String get approveClientTitle => 'Approve device';

  @override
  String get rejectClient => 'Reject';

  @override
  String get clientRejected =>
      'The device was rejected or does not exist anymore.';

  @override
  String get clientPending => 'Waiting for approval';

  @override
  String get decideLater => 'Decide later';

  @override
  String get pendingClientQuestion => 'Device not approved yet';

  @override
  String get pendingClientInfo =>
      'The device receives no data until you approve it. You find it in the list of devices. Rejecting deletes it.';

  @override
  String get confirmationCode => 'Confirmation code';

  @override
  String get codeMatches => 'Matches';

  @override
  String get codeDiffers => 'Does not match';

  @override
  String get personChecked => 'Person checked';

  @override
  String get codeNotSupported =>
      'The app of the device is too old and shows no code. Check that you know the person and that they are registering the device right now.';

  @override
  String get enterCodeHint => 'Enter the 4 digits shown on the device.';

  @override
  String get compareCodeHint => 'Does the device show the same digits?';

  @override
  String get wrongCode =>
      'The code is wrong. The device is deleted after 5 wrong codes.';

  @override
  String get settingsDevicesInfo => 'Registration of new devices';

  @override
  String get confirmationOff => 'Off';

  @override
  String get confirmationCompare => 'Compare';

  @override
  String get confirmationEnter => 'Enter';

  @override
  String get confirmationOffInfo => 'New devices are approved without a code.';

  @override
  String get confirmationCompareInfo =>
      'Device and admin app show the same 4 digits, the admin compares them.';

  @override
  String get confirmationEnterInfo =>
      'Only the device shows 4 digits, the admin enters them.';

  @override
  String get confirmationOldApps =>
      'Update all admin and registration apps of this server first. Versions before 4.1.0 can not approve devices with this setting.';

  @override
  String get records => 'Records';

  @override
  String get adminUsers => 'Admins';

  @override
  String get devices => 'Devices';

  @override
  String get settings => 'Settings';

  @override
  String get logout => 'Logout';

  @override
  String get navLibrary => 'Library';

  @override
  String get navListeners => 'Listeners';

  @override
  String get navAdministration => 'Administration';

  @override
  String get navOperations => 'Operations';

  @override
  String get profile => 'Profile';

  @override
  String get relogin =>
      'You were automatically logged out! Please login again!';

  @override
  String get advanced => 'Advanced';

  @override
  String get add => 'Add';

  @override
  String get remove => 'Remove';

  @override
  String get open => 'Open';

  @override
  String get select => 'Select';

  @override
  String get cancel => 'Cancel';

  @override
  String get filter => 'Filter';

  @override
  String get filterByGroup => 'Filter by this group';

  @override
  String get removeAllFilters => 'Remove all filters';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get playbackPosition => 'Playback position';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsAccountInfo => 'User, password and sessions';

  @override
  String get settingsAppearance => 'Appearance & language';

  @override
  String get settingsAppearanceInfo => 'Light or dark, colors and language';

  @override
  String get settingsRecordsInfo => 'Display of the records list';

  @override
  String get groupingInfo => 'What the records in the list are grouped by';

  @override
  String get groupAlbumFirst => 'Show album before date';

  @override
  String get settingsUploadInfo => 'Bitrates, validation and backup';

  @override
  String get settingsShareInfo => 'Defaults and your links';

  @override
  String get settingsSyncInfo => 'Retention of the audit log';

  @override
  String get settingsAiInfo => 'Processing by the AI';

  @override
  String get settingsStatisticsInfo => 'Collection and retention';

  @override
  String get settingsStorageInfo => 'Usage and warning threshold';

  @override
  String get settingsCacheInfo => 'Cached images';

  @override
  String get connectionSettingsInfo => 'Address and QR code to connect the app';

  @override
  String get sessionsInfo => 'Devices you are signed in on';

  @override
  String get defaultBitrateInfo => 'Bitrate used to compress new records';

  @override
  String get genreBitratesInfo => 'Own bitrate for single genres';

  @override
  String get uploadValidationInfo => 'Which MP3 tags must be set on upload';

  @override
  String get shareSettingsInfo => 'Validity and limits of shared links';

  @override
  String get shareMyLinksInfo => 'View and delete the links you created';

  @override
  String get themeModeInfo => 'Light, dark or like the system';

  @override
  String get colorsInfo => 'Color scheme of the app';

  @override
  String get languageInfo => 'Language of the interface';

  @override
  String get statisticsYearsInfo => 'How many years stay summarized';

  @override
  String get cacheRemoveTimeInfo => 'How long images stay cached';

  @override
  String get licensesInfo => 'Licenses of the used packages';

  @override
  String get versionInfo => 'Version of the admin app';

  @override
  String get noSettingsFound => 'No matching setting';

  @override
  String get shortcuts => 'Keyboard shortcuts';

  @override
  String get shortcutsInfo => 'Keyboard control';

  @override
  String get shortcutSearch => 'Focus the search';

  @override
  String get shortcutSettings => 'Open the settings';

  @override
  String get shortcutSave => 'Save the form';

  @override
  String get shortcutClose => 'Close the form';

  @override
  String get shortcutReload => 'Reload the list';

  @override
  String get keyControl => 'Ctrl';

  @override
  String get keyDelete => 'Del';

  @override
  String get addGroup => 'Group';

  @override
  String get cover => 'Cover';

  @override
  String get enlargeCover => 'Enlarge cover';

  @override
  String get enlargeQrCode => 'Enlarge QR code';

  @override
  String stepOf(int step, int count) {
    return 'Step $step of $count';
  }

  @override
  String uploadRunning(int count, int percent) {
    return '$count running · $percent %';
  }

  @override
  String get uploadDone => 'Uploads done';

  @override
  String get registerStepScan => 'Scan';

  @override
  String get registerStepConfirm => 'Validation';

  @override
  String get registerStepCheck => 'Check similar';

  @override
  String get registerStepData => 'Name the device';

  @override
  String get registerStepDone => 'Registered';

  @override
  String get deleteQuestion => 'Delete permanently?';

  @override
  String get saveNow => 'Save now';

  @override
  String get stepBack => 'Back';

  @override
  String get uploadNavigation => 'Upload';

  @override
  String get uploads => 'Uploads';

  @override
  String get uploadStart => 'Upload';

  @override
  String get uploadDrop => 'Drop audio files or folders here';

  @override
  String uploadUnsupported(Object files) {
    return 'Format is not supported, skipped: $files';
  }

  @override
  String get uploadQueueEmpty => 'No uploads yet.';

  @override
  String get uploadCancel => 'Cancel upload';

  @override
  String get uploadClear => 'Remove finished';

  @override
  String get uploadOpen => 'Open the upload page';

  @override
  String uploadProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get uploadFileTooLarge => 'File is too large.';

  @override
  String get uploadStateWaiting => 'Waiting';

  @override
  String get uploadStateUploading => 'Uploading';

  @override
  String get uploadStateDone => 'Uploaded';

  @override
  String get uploadStateInvalid => 'Invalid';

  @override
  String get uploadStateFailed => 'Failed';

  @override
  String get uploadStateCancelled => 'Cancelled';

  @override
  String updateAvailable(String version) {
    return 'Update $version available';
  }

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get saved => 'Saved';

  @override
  String get discardChanges => 'Discard changes?';

  @override
  String get discardChangesInfo =>
      'The changes in this form have not been saved yet.';

  @override
  String get discard => 'Discard';

  @override
  String get apply => 'Apply';

  @override
  String get requiredHint => '* Required';

  @override
  String get grouping => 'Group by';

  @override
  String get groupingDateAlbum => 'Date + album';

  @override
  String get groupingDate => 'Date';

  @override
  String get groupingNone => 'None';

  @override
  String get groupingAlbum => 'Album';

  @override
  String get groupingArtist => 'Artist';

  @override
  String get groupingGenre => 'Genre';

  @override
  String get groupingMonth => 'Month';

  @override
  String get groupingYear => 'Year';

  @override
  String get groupingLanguage => 'Language';

  @override
  String get withoutAlbum => 'Without album';

  @override
  String get withoutArtist => 'Without artist';

  @override
  String get withoutGenre => 'Without genre';

  @override
  String get withoutLanguage => 'Without language';

  @override
  String get shortcutNew => 'Create new';

  @override
  String get shortcutDelete => 'Delete (with confirmation)';

  @override
  String get shortcutMove => 'Choose a row';

  @override
  String get shortcutOpen => 'Open the row';

  @override
  String get shortcutArea => 'Open an area';

  @override
  String get shortcutsGeneral => 'General';

  @override
  String get shortcutsList => 'Lists';

  @override
  String get shortcutsForm => 'Form';

  @override
  String get moreActions => 'More actions';

  @override
  String get settingsInfo => 'Version and licenses';

  @override
  String get general => 'General';

  @override
  String get next => 'Next';

  @override
  String get edit => 'Edit';

  @override
  String get secretStored => 'Stored';

  @override
  String get transcriptSave => 'Save transcript';

  @override
  String get transcriptSaved => 'Transcript saved';

  @override
  String get transcriptTimed => 'With times';

  @override
  String get transcriptSeek => 'Play from here';

  @override
  String get search => 'Search';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get save => 'Save';

  @override
  String get noChanges => 'No changes';

  @override
  String get confirmAccount => 'Please update your password to proceed.';

  @override
  String get actualPassword => 'Actual password';

  @override
  String get newPassword => 'New Password';

  @override
  String get confirmNewPassword => 'Confirm password';

  @override
  String get invalidConfirmPasswords =>
      'New password does not match verification.';

  @override
  String get updatePasswordFailed => 'Updating password failed!';

  @override
  String get passwordNotChanged =>
      'The new password must differ from the current one.';

  @override
  String get actualUser => 'Actual user';

  @override
  String get changePassword => 'Change Password';

  @override
  String get noData => 'No records were found!';

  @override
  String get loadFailed => 'Could not be loaded.';

  @override
  String get reload => 'Reload';

  @override
  String get folderUp => 'One level up';

  @override
  String get fastActions => 'Quick edit';

  @override
  String get editClient => 'Edit device';

  @override
  String get registerClient => 'Register client';

  @override
  String get displayName => 'Name';

  @override
  String get invalidDisplayName => 'Please enter a name!';

  @override
  String get deleteConfirmation =>
      'Are you really want to delete the selected records?';

  @override
  String get yes => 'Yes';

  @override
  String get createUser => 'Create admin';

  @override
  String get editUser => 'Edit admin';

  @override
  String get notFound => 'The requested record wasn\'t found!';

  @override
  String get retrieveTokenFailed => 'A token could not be retrieved!';

  @override
  String get connectingToServer => 'Connecting to the server …';

  @override
  String get invalidDeviceName => 'Please enter a device name!';

  @override
  String get deviceName => 'Device name';

  @override
  String lastTokenRefresh(String date) {
    return 'Last activity: $date';
  }

  @override
  String get groups => 'Groups';

  @override
  String get groupName => 'Group name';

  @override
  String get createGroup => 'Create group';

  @override
  String get editGroup => 'Edit group';

  @override
  String get groupIsDefault => 'Default group';

  @override
  String get groupIsDefaultHint =>
      'Group will be assigned per default on client creation.';

  @override
  String get invalidGroupName => 'Please enter a name!';

  @override
  String get invalidGroupIsDefault =>
      'Please specify, whether the group is a default group or not!';

  @override
  String get uploading => 'Uploading files.';

  @override
  String get unknown => 'Unknown';

  @override
  String get date => 'Date';

  @override
  String get artist => 'Artist';

  @override
  String get genre => 'Genre';

  @override
  String get album => 'Album';

  @override
  String toLargeFile(String fileName) {
    return 'File $fileName is to large.';
  }

  @override
  String uploadingFileFailed(String fileName, String error) {
    return 'An error occurred while uploading the file $fileName: $error';
  }

  @override
  String get invalidMp3File => 'The file is no valid audio file.';

  @override
  String get invalidFileNoContent => 'File has no content.';

  @override
  String get uploadFolder => 'Upload folder';

  @override
  String get uploadFiles => 'Upload files';

  @override
  String get actualConnectionSettings => 'Actual connection settings';

  @override
  String get editRecord => 'Edit record';

  @override
  String get title => 'Title';

  @override
  String get invalidTitle => 'A title must be specified.';

  @override
  String get uploadFinished => 'Upload finished.';

  @override
  String get notUploadedFiles => 'Following files were not uploaded.';

  @override
  String get uploadSettings => 'Upload settings';

  @override
  String get compressionRate => 'Bitrate in kbit/s';

  @override
  String get compressionInfo =>
      'Compression occurs at the next upload. With an empty bitrate 192 kbit/s apply.';

  @override
  String get invalidCompressionRate => 'The value must be greater than zero.';

  @override
  String get version => 'Version';

  @override
  String get back => 'back';

  @override
  String get folder => 'Folder';

  @override
  String get selectGroups => 'Select the groups for the records';

  @override
  String get language => 'Language';

  @override
  String get defaults => 'Default';

  @override
  String get editBitrates => 'Edit bitrates';

  @override
  String get bitrates => 'Bitrates';

  @override
  String get bitrate => 'Bitrate';

  @override
  String get info => 'Info';

  @override
  String get ok => 'Ok';

  @override
  String get livestreams => 'Livestreams';

  @override
  String get editLivestream => 'Edit live stream';

  @override
  String get createLivestream => 'Create live stream';

  @override
  String get streamUrl => 'Url to live stream';

  @override
  String get streamUrlHint =>
      'Internal url to streaming endpoint: http://<address>:<port>';

  @override
  String get similarClients => 'Similar Devices';

  @override
  String get onlyNew => 'New';

  @override
  String get uploadValidation => 'MP3-Tag Validation';

  @override
  String get uploadValidLanguage => 'Language is set';

  @override
  String get uploadValidTitle => 'Title is set';

  @override
  String get uploadValidNumber => 'Tracknumber is set';

  @override
  String get uploadValidCover => 'Cover is set';

  @override
  String get uploadValidArtist => 'Artist is set';

  @override
  String get uploadValidAlbum => 'Album is set';

  @override
  String get uploadValidGenre => 'Genre is set';

  @override
  String get uploadValidAlbums => 'Valid albums';

  @override
  String get uploadValidAlbumInfo =>
      'Choose known albums or type others. Without a choice all albums are valid.';

  @override
  String get uploadValidGenres => 'Valid genres';

  @override
  String get uploadValidGenreInfo =>
      'Choose known genres or type others. Without a choice all genres are valid.';

  @override
  String get uploadValidFilename => 'File name template';

  @override
  String get uploadValidFilenameInfo =>
      'File name must meet special format. Regex. Standard no restriction.';

  @override
  String get uploadInvalidLanguage => 'Language is not set or unknown.';

  @override
  String get uploadInvalidAlbum => 'Album is not set.';

  @override
  String get uploadInvalidAlbums => 'Album is invalid.';

  @override
  String get uploadInvalidGenre => 'Genre is not set.';

  @override
  String get uploadInvalidGenres => 'Genre is invalid.';

  @override
  String get uploadInvalidArtist => 'Artist is not set.';

  @override
  String get uploadInvalidTitle => 'Title is not set.';

  @override
  String get uploadInvalidNumber => 'Track number is not set.';

  @override
  String get uploadInvalidCover => 'Cover is not available.';

  @override
  String get uploadInvalidFilenameFormat =>
      'File name does not match expected format.';

  @override
  String get uploadValidFailed =>
      'An unexpected error occurred while uploading.';

  @override
  String get doNotValidate => 'Do not validate';

  @override
  String get validate => 'Validate';

  @override
  String get required => 'Required';

  @override
  String get assignTo => 'Assign';

  @override
  String get selectLoaded => 'Select all loaded elements';

  @override
  String get makeUndeletable => 'Not deletable';

  @override
  String get lock => 'Lock';

  @override
  String get newUpdate => 'Install update?';

  @override
  String get later => 'Later';

  @override
  String get checkUpdate => 'Check new features and improvements.';

  @override
  String get updateInstall => 'Update and install';

  @override
  String get downloading => 'Downloading...';

  @override
  String get updateDownloadFailed => 'Download failed. Try again.';

  @override
  String newVersion(String latestVersion) {
    return 'A new Version $latestVersion is available.';
  }

  @override
  String oldVersion(String appVersion) {
    return 'You are currently running version $appVersion.';
  }

  @override
  String get inactive => 'Inactive';

  @override
  String get clientOnline => 'Online';

  @override
  String get clientListening => 'Listening';

  @override
  String get cacheSettings => 'Memory management';

  @override
  String get cacheRemove => 'Clear cache';

  @override
  String get cacheRemoveTime => 'Clear after';

  @override
  String get cacheRangeWeek => '1 Week';

  @override
  String get cacheRangeMonth => '1 Month';

  @override
  String get cacheRangeYear => '1 Year';

  @override
  String get cacheRangeNever => 'Never';

  @override
  String get cacheCleared => 'Cache was cleared successfully.';

  @override
  String get cacheClearedFailed => 'Cache could not be cleared.';

  @override
  String get instance => 'Instance';

  @override
  String get syncUnsupported =>
      'The server does not support the synchronization. Update the server to use it.';

  @override
  String get sync => 'Sync';

  @override
  String notOwned(String owner) {
    return 'Properties can be edited only by owner \'$owner\'.';
  }

  @override
  String get assignAndRemove => 'Assume data and delete.';

  @override
  String get assign => 'Assume data and keep the old device.';

  @override
  String get assignFailed => 'The favorites and settings could not be assumed.';

  @override
  String get peers => 'Instances';

  @override
  String get invitations => 'Invitations';

  @override
  String get audit => 'Audit log';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get close => 'Close';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied.';

  @override
  String get unlink => 'Remove registration';

  @override
  String get synchronize => 'Synchronize';

  @override
  String get unassigned => 'Unassigned';

  @override
  String get recordsOfInstance => 'Records of instance';

  @override
  String get peerStateRequested => 'Requested';

  @override
  String get peerStatePendingApproval => 'Waiting for approval';

  @override
  String get peerStateResponsePending => 'Approved, response pending';

  @override
  String get peerStateLinked => 'Linked';

  @override
  String get peerStateRejected => 'Rejected';

  @override
  String peerKeysUpdatedAt(String date) {
    return 'Keys last updated: $date';
  }

  @override
  String get peerPendingApprovalInfo =>
      'The instance wants to synchronize records with this instance. After approval the partner is informed and the synchronization is enabled according to the rules. A rejected request is deleted.';

  @override
  String get peerRequestedInfo =>
      'The request was sent and waits for the approval of the admin of the partner.';

  @override
  String get peerUrl => 'Address of the partner';

  @override
  String get invitationCode => 'Invitation code';

  @override
  String get requestRegistration => 'Request registration';

  @override
  String get requestRegistrationSend => 'Request';

  @override
  String get requestRegistrationInfo =>
      'Enter the HTTPS address of the partner and the invitation code created by the admin of the partner.';

  @override
  String get invitationCreated => 'Invitation created';

  @override
  String invitationInfo(String date) {
    return 'Pass the address and the code to the admin of the partner. The code can be used once until $date and is not shown again.';
  }

  @override
  String invitationExpiresAt(String date) {
    return 'Valid until $date';
  }

  @override
  String get outgoingRules => 'Outgoing rules';

  @override
  String get incomingRules => 'Incoming rules';

  @override
  String get outgoingRule => 'Outgoing rule';

  @override
  String get incomingRule => 'Incoming rule';

  @override
  String get outgoingRulesInfo =>
      'Own records matching a rule are sent to the partner. Nothing is sent without a rule. Rules only apply to new records or manual synchronizations.';

  @override
  String get incomingRulesInfo =>
      'Received records are assigned to the groups of the most specific matching rule. Without a matching rule they are unassigned.';

  @override
  String get ruleInfo =>
      'Several values of one criterion are combined with OR, the criteria with AND. Received records are matched by name, ignoring the case.';

  @override
  String get ruleEmptyMatchesAll => 'Empty matches all.';

  @override
  String get ruleMatchesAll => 'All records';

  @override
  String get ruleGroups => 'Groups of received records';

  @override
  String unlinkTitle(String instance) {
    return 'Remove registration of $instance';
  }

  @override
  String get unlinkInfo =>
      'The synchronization is stopped and the partner is informed. Synchronized records are kept unless you delete them.';

  @override
  String get unlinkDeleteRecords => 'Delete synchronized records';

  @override
  String unlinkDeleteRecordsInfo(String instance) {
    return 'All records received from $instance are deleted here, locked ones too. $instance is asked to delete the records of this instance.';
  }

  @override
  String unlinkKeepRecordsInfo(String instance) {
    return 'The records received from $instance are kept here and can be deleted manually.';
  }

  @override
  String get unlinkLocally => 'Remove locally only';

  @override
  String unlinkLocallyInfo(String instance) {
    return '$instance could not be informed. If you remove the registration locally only, $instance keeps the registration until the admin of the partner removes it.';
  }

  @override
  String unlinkLocallyDeleteInfo(String instance) {
    return '$instance could not be informed. If you remove the registration locally only, the records received from $instance are deleted here. The records of this instance are kept by $instance.';
  }

  @override
  String registrationReceived(String instance) {
    return 'New registration request from $instance.';
  }

  @override
  String syncResult(int queued, int skipped) {
    return '$queued transfers queued, $skipped records skipped.';
  }

  @override
  String get federationDisabled =>
      'The synchronization is not configured on the server.';

  @override
  String get federationInvalidUrl =>
      'The address must be a valid HTTPS address.';

  @override
  String get federationRemoteUnreachable => 'The partner is not reachable.';

  @override
  String get federationRemoteRejected =>
      'The partner rejected the request. Check the invitation code.';

  @override
  String get federationInvalidDiscovery =>
      'The partner returns invalid information.';

  @override
  String get federationInstanceConflict =>
      'An instance with this name is already registered.';

  @override
  String get federationInvalidState =>
      'The action is not possible in the current state of the partner.';

  @override
  String get federationInvalidInvitation => 'The invitation code is invalid.';

  @override
  String auditRecords(int count) {
    return '$count records';
  }

  @override
  String get auditStatus => 'Status';

  @override
  String get auditSource => 'Source';

  @override
  String get auditTarget => 'Target';

  @override
  String get auditTransaction => 'Transaction';

  @override
  String get auditMessage => 'Message';

  @override
  String get auditSuccess => 'Successful';

  @override
  String get auditFailed => 'Failed';

  @override
  String get auditSkipped => 'Skipped';

  @override
  String get auditRegistrationRequested => 'Registration requested';

  @override
  String get auditRegistrationReceived => 'Registration request received';

  @override
  String get auditRegistrationApproved => 'Registration approved';

  @override
  String get auditRegistrationRejected => 'Registration rejected';

  @override
  String get auditUnlinked => 'Registration removed';

  @override
  String get auditKeysChanged => 'Keys changed';

  @override
  String get auditRecordPushed => 'Record sent';

  @override
  String get auditRecordReceived => 'Record received';

  @override
  String get auditRecordUpdated => 'Record updated';

  @override
  String get auditRecordDeleted => 'Record deleted';

  @override
  String get auditRecordsRemoved => 'Records removed';

  @override
  String rejectTitle(String instance) {
    return 'Reject request of $instance';
  }

  @override
  String rejectInfo(String instance) {
    return '$instance is informed about the rejection and the request is deleted. If $instance is not reachable, the request is deleted anyway. $instance needs a new invitation code for a new request.';
  }

  @override
  String get auditNewEntries => 'New entries – reload';

  @override
  String get auditRetention => 'Keep audit log';

  @override
  String get auditRetentionInfo =>
      'Older entries of the synchronization audit log are deleted automatically.';

  @override
  String get retentionThreeMonths => '3 Months';

  @override
  String get retentionSixMonths => '6 Months';

  @override
  String get invitationAddress => 'Address of this instance';

  @override
  String get rules => 'Rules';

  @override
  String get ruleAllInstances => 'All instances';

  @override
  String get ruleEmptyAllInstances =>
      'Empty applies to all instances, also to instances linked later.';

  @override
  String get peerNoRules => 'No rule applies to this instance.';

  @override
  String get peerRulesInfo =>
      'Rules are managed under Sync → Rules. Rules restricted to the instance take precedence over rules for all instances.';

  @override
  String approveTitle(String instance) {
    return 'Approve request of $instance';
  }

  @override
  String approveInfo(String instance, int count) {
    return '$instance is informed and the synchronization is enabled. From then on $count outgoing rules apply to $instance: new own records matching them are sent to $instance.';
  }

  @override
  String get ruleSourceGroups => 'Groups of the records which are sent';

  @override
  String receivedFrom(String owner) {
    return 'Received from $owner';
  }

  @override
  String get syncState => 'Synchronization';

  @override
  String get syncStateReceived => 'Received';

  @override
  String get syncStateSent => 'Sent';

  @override
  String get syncStateProblem => 'Problem';

  @override
  String get syncStateNone => 'Not synchronized';

  @override
  String syncProblemWith(String instance) {
    return 'Synchronization with $instance failed';
  }

  @override
  String get syncProblemFailed =>
      'Failed finally. Try again with “Synchronize”.';

  @override
  String syncProblemRetry(String date) {
    return 'Next attempt: $date';
  }

  @override
  String syncSentCount(int count) {
    return 'Sent to $count instances';
  }

  @override
  String syncProblemCount(int count) {
    return '$count problems';
  }

  @override
  String get auditResult => 'Result';

  @override
  String get auditDirection => 'Direction';

  @override
  String get auditAction => 'Action';

  @override
  String get auditIncoming => 'Incoming';

  @override
  String get auditOutgoing => 'Outgoing';

  @override
  String get auditFilterReset => 'Reset filters';

  @override
  String get auditSelectionClear => 'Clear selection';

  @override
  String get auditDeleteSelected => 'Delete selected';

  @override
  String auditDeleteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries will be deleted.',
      one: '1 entry will be deleted.',
    );
    return '$_temp0 Continue?';
  }

  @override
  String get auditFilterRemove => 'Remove filter';

  @override
  String get invitationNew => 'New invitation';

  @override
  String get invitationNewInfo =>
      'An invitation code is created, which a partner instance can use once to register.';

  @override
  String get create => 'Create';

  @override
  String get auditRecordRemoved => 'Record no longer available';

  @override
  String get auditPending => 'Pending';

  @override
  String get invitationValidity => 'Validity';

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String durationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get syncStatePending => 'Sending';

  @override
  String get auditRecordRevoked => 'Synchronization revoked';

  @override
  String get auditAddressChanged => 'Address changed';

  @override
  String get federationInvalidPeer => 'A selected instance is not linked.';

  @override
  String get federationUnknownKeys =>
      'The instance at the new address cannot prove that it owns a known key. If its keys were replaced as well, remove the registration and request it again.';

  @override
  String get revokeSync => 'Revoke synchronization';

  @override
  String get revokeSyncInfo =>
      'The records are removed on the selected instances and kept here. They are not sent there automatically or with folders anymore until they are synchronized again one by one.';

  @override
  String revokeResult(int count) {
    return '$count removals on partners scheduled.';
  }

  @override
  String transferPercent(int percent) {
    return '$percent %';
  }

  @override
  String transferWaiting(String date) {
    return 'Waiting until $date';
  }

  @override
  String get allInstances => 'All instances';

  @override
  String get changeAddress => 'Change address';

  @override
  String changeAddressTitle(String instance) {
    return 'Change address of $instance';
  }

  @override
  String changeAddressInfo(String instance) {
    return '$instance must be reachable at the new address with the same name and sign with a known key. Open transfers are retried immediately afterwards.';
  }

  @override
  String addressChanged(String instance, String url) {
    return '$instance is reachable at $url now.';
  }

  @override
  String syncRevokedAt(String date) {
    return 'Synchronization revoked on $date';
  }

  @override
  String syncPendingCount(int count) {
    return '$count transfers open';
  }

  @override
  String syncRevokedCount(int count) {
    return 'Revoked for $count instances';
  }

  @override
  String get changeCover => 'Change cover';

  @override
  String get removeCover => 'Remove cover';

  @override
  String get invalidCover =>
      'The cover must be a JPEG or PNG image and must not be larger than the server allows (8 MB by default).';

  @override
  String get licenses => 'Licenses';

  @override
  String get announcements => 'Announcements';

  @override
  String get createAnnouncement => 'Create announcement';

  @override
  String get editAnnouncement => 'Edit announcement';

  @override
  String get announcementsNotSupported =>
      'The server does not support announcements. Update the server to use announcements.';

  @override
  String get announcementActive => 'active';

  @override
  String get announcementTargetInfo =>
      'Without selected groups and devices the announcement is shown to all devices.';

  @override
  String get message => 'Message';

  @override
  String get invalidMessage => 'A message must be specified.';

  @override
  String get severity => 'Type';

  @override
  String get severityInfo => 'Information';

  @override
  String get severityMaintenance => 'Maintenance';

  @override
  String get severityImportant => 'Important';

  @override
  String get limitPeriod => 'Limit period';

  @override
  String get limitPeriodInfo =>
      'The announcement is deleted automatically when it expires.';

  @override
  String get validUntilDeleted => 'Valid until deleted';

  @override
  String get validFrom => 'Valid from';

  @override
  String get validTo => 'Valid to';

  @override
  String validFromDate(Object date) {
    return 'from $date';
  }

  @override
  String validToDate(Object date) {
    return 'until $date';
  }

  @override
  String get validAlways => 'Unlimited';

  @override
  String get invalidPeriod => 'The end must be after the start.';

  @override
  String get noDevicesSelected => 'No devices selected';

  @override
  String get share => 'Share';

  @override
  String get shareValidFor => 'Validity';

  @override
  String get shareValid1Hour => '1 hour';

  @override
  String get shareValid1Day => '1 day';

  @override
  String get shareValid7Days => '7 days';

  @override
  String get shareValid30Days => '30 days';

  @override
  String get shareValid90Days => '90 days';

  @override
  String get shareSingleUse => 'Single-use link';

  @override
  String get shareSingleUseHint =>
      'The link can be opened for download only once.';

  @override
  String get shareAllowListening => 'Allow listening in the browser';

  @override
  String get shareAllowListeningHint =>
      'Recipients can listen to the records on the share page in the browser.';

  @override
  String get shareListening => 'Allow listening';

  @override
  String get shareUseAsDefault =>
      'Use as default and do not ask again when sharing';

  @override
  String get shareLinkCreated => 'Share link created';

  @override
  String get shareLinkHint =>
      'Anyone who opens the link can download the records without the app. Multiple records are provided as a ZIP archive.';

  @override
  String get linkCopied => 'Link copied.';

  @override
  String get shareRulesInfo =>
      'Clients of the selected groups may share records that match the rule. Within a criterion one match is enough, all criteria must match. Without a rule clients must not share.';

  @override
  String get addShareRule => 'Create rule';

  @override
  String get editShareRule => 'Edit rule';

  @override
  String get shareRuleName => 'Name';

  @override
  String get shareRuleNameHint =>
      'Without a name the list shows the genres, albums and artists of the rule.';

  @override
  String get shareRuleNoGroup => 'Every rule needs at least one group.';

  @override
  String get shareRuleEmpty =>
      'Every rule needs at least one genre, album or artist, or it applies to all records.';

  @override
  String get shareNotSupported =>
      'The server does not support sharing. Update the server to share records.';

  @override
  String get shareAllRecords => 'Share all records';

  @override
  String get shareAllRecordsInfo =>
      'Clients of the groups may share all records they can access. Genre, album and artist are not considered then.';

  @override
  String get shareSettings => 'Share links';

  @override
  String get shareMyLinks => 'My active links';

  @override
  String get shareNoLinks => 'No active links.';

  @override
  String shareLinkRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordings',
      one: '1 recording',
    );
    return '$_temp0';
  }

  @override
  String shareLinkCreatedAt(String date) {
    return 'Created on $date';
  }

  @override
  String get shareLinkDeleteInfo =>
      'The link becomes invalid immediately. Whoever already received it can no longer download anything.';

  @override
  String get shareAdminLinks => 'My links';

  @override
  String get shareClientLinks => 'Links of clients';

  @override
  String get shareSearchLinks => 'Search links';

  @override
  String get shareSearchLinksInfo =>
      'Links to searches contain only a short token. The server stores the filters of the search, equal searches get the same token. If a link is not opened for this time, it is deleted and stops working.';

  @override
  String get shareSearchLinkRetention => 'Keep after last opened';

  @override
  String get shareUserSettingsAllowed =>
      'Clients choose the link settings themselves';

  @override
  String get shareUserSettingsInfo =>
      'Off: the following settings apply to links of clients. On: clients choose validity and single-use link in the app themselves.';

  @override
  String shareTooMany(int limit) {
    return 'A link can contain $limit records at most. Select fewer records or a smaller folder and create several links if needed.';
  }

  @override
  String get sessions => 'Signed-in devices';

  @override
  String get sessionThisDevice => 'This device';

  @override
  String get sessionUnknownDevice => 'Unknown device';

  @override
  String sessionSignedInAt(String date) {
    return 'Signed in since $date';
  }

  @override
  String sessionLastActivity(String date) {
    return 'Last active on $date';
  }

  @override
  String get sessionEnd => 'End session';

  @override
  String get sessionEndInfo =>
      'The session is ended. The device is signed out at the latest when its login is renewed next.';

  @override
  String get logoutAllDevices => 'Sign out on all devices';

  @override
  String get logoutAllDevicesInfo =>
      'All sessions including this one are ended. Afterwards every device has to sign in again.';

  @override
  String get storage => 'Storage';

  @override
  String get storageRecords => 'Media';

  @override
  String get storageData => 'Server & database';

  @override
  String storageUsage(String used, String total, String percent) {
    return '$used of $total used ($percent %)';
  }

  @override
  String get storageWarningThreshold => 'Warn from';

  @override
  String get storageWarningThresholdInfo =>
      'From this usage on a notice to extend the storage is shown.';

  @override
  String storageFull(String name, int percent) {
    return 'Storage \"$name\" is $percent % full. Please extend the storage.';
  }

  @override
  String get assignAndRemoveConfirmation =>
      'Groups as well as favorites and settings backed up on the server are assumed for the new device. Afterwards the old device is deleted. Continue?';

  @override
  String get favoritesTransferFailed =>
      'The favorites and settings could not be transferred. The old device was not deleted.';

  @override
  String get themeMode => 'Mode';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get colors => 'Colors';

  @override
  String get paletteWekode => 'Default';

  @override
  String get paletteSystem => 'System colors';

  @override
  String get paletteOcean => 'Ocean';

  @override
  String get paletteForest => 'Forest';

  @override
  String get paletteViolet => 'Violet';

  @override
  String get paletteCoral => 'Coral';

  @override
  String get paletteAmber => 'Amber';

  @override
  String get paletteRose => 'Rose';

  @override
  String get languageSystem => 'System language';

  @override
  String get display => 'Appearance';

  @override
  String get paletteSky => 'Sky';

  @override
  String get paletteIndigo => 'Indigo';

  @override
  String get paletteOlive => 'Olive';

  @override
  String get paletteSun => 'Sun';

  @override
  String get paletteGraphite => 'Graphite';

  @override
  String get paletteCocoa => 'Cocoa';

  @override
  String get statistics => 'Statistics';

  @override
  String get statisticsDisabled =>
      'Statistics are disabled – enable them in the settings';

  @override
  String get statisticsEnabled => 'Record listening statistics';

  @override
  String get statisticsEnabledInfo =>
      'Only anonymous counters per day, without assignment to devices.';

  @override
  String get statisticsRetentionDays => 'Keep daily statistics';

  @override
  String get statisticsRetentionDaysInfo =>
      'Afterwards only the sums per year remain.';

  @override
  String get statisticsYears => 'Keep yearly statistics';

  @override
  String daysCount(int count) {
    return '$count days';
  }

  @override
  String yearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get periodCustom => 'Period';

  @override
  String get periodYears => 'Years';

  @override
  String get kpiPlays => 'Plays';

  @override
  String get kpiListeningTime => 'Listening time';

  @override
  String get kpiAveragePlay => 'Ø per play';

  @override
  String get kpiCompleted => 'Played to the end';

  @override
  String get kpiSkipped => 'Skipped';

  @override
  String get kpiListeners => 'Ø listeners per day';

  @override
  String get kpiCoverage => 'Catalogue played';

  @override
  String get kpiLivestreamTime => 'Livestream listening time';

  @override
  String get kpiOnlineNow => 'Online now';

  @override
  String kpiListeningNow(int count) {
    return '$count listening';
  }

  @override
  String comparedToPrevious(String change) {
    return '$change vs. previous period';
  }

  @override
  String get timeline => 'Course';

  @override
  String get topLists => 'Top 10';

  @override
  String get artists => 'Artists';

  @override
  String get albums => 'Albums';

  @override
  String get genres => 'Genres';

  @override
  String get languages => 'Languages';

  @override
  String get similarTitles => 'Similar titles';

  @override
  String get metricListeners => 'Ø listeners';

  @override
  String get metricLivestreamListeners => 'Ø live listeners';

  @override
  String get peakTimes => 'Listening times';

  @override
  String get layoutWeekdayHour => 'Weekday × hour';

  @override
  String get layoutMonthWeekday => 'Month × weekday';

  @override
  String get layoutYearMonth => 'Year × month';

  @override
  String get unplayedRecords => 'Never played';

  @override
  String get deletedEntry => 'Unknown';

  @override
  String variantsCount(int count) {
    return '$count versions';
  }

  @override
  String get statisticsEmpty => 'Nothing was played in this period yet.';

  @override
  String get export => 'Export';

  @override
  String get exportPdf => 'PDF report';

  @override
  String get exportCsv => 'CSV (Excel)';

  @override
  String get exportSaved => 'Report saved';

  @override
  String get loadMore => 'Load more';

  @override
  String heatmapCell(String plays, String time, String listeners) {
    return 'Plays $plays · listening time $time · Ø $listeners listeners';
  }

  @override
  String heatmapLivestreamCell(String listeners) {
    return 'Ø $listeners live listeners';
  }

  @override
  String durationHoursMinutes(int hours, String minutes) {
    return '$hours h $minutes min';
  }

  @override
  String durationMinutesSeconds(String minutes, String seconds) {
    return '$minutes:$seconds min';
  }

  @override
  String get statisticsPrivacy =>
      'Anonymous counters without reference to single devices.';

  @override
  String get legendLess => 'less';

  @override
  String get legendMore => 'more';

  @override
  String get metricSkipRate => 'Skip rate';

  @override
  String skipRateHint(int count) {
    return 'Only entries with at least $count plays.';
  }

  @override
  String skipRateValue(String rate) {
    return '$rate skipped';
  }

  @override
  String get trendsTitle => 'Rising and falling';

  @override
  String get trendsRising => 'Rising';

  @override
  String get trendsFalling => 'Falling';

  @override
  String get trendsNone => 'No change compared to the previous period.';

  @override
  String get discoveredTitle => 'Newly discovered';

  @override
  String get discoveredHint =>
      'Records played for the first time in this period.';

  @override
  String get discoveredUnknown =>
      'There are no statistics before this period yet.';

  @override
  String get kpiTopTenShare => 'Share of the top 10';

  @override
  String get kpiTopTenShareNote => 'of the plays';

  @override
  String get genreTrendTitle => 'Genre course';

  @override
  String genreTrendHint(String bucket) {
    return 'Share of all plays per $bucket.';
  }

  @override
  String get bucketWeek => 'week';

  @override
  String get bucketMonth => 'month';

  @override
  String get bucketYear => 'year';

  @override
  String get kpiOnlineNowInfo =>
      'Devices connected to the server right now and how many of them are playing something. Only devices sharing their online status, so there can be more.';

  @override
  String get kpiPlaysInfo =>
      'Change of the plays of at least 10 seconds compared to the previous period. Only devices sharing their listening statistics, without offline playlists.';

  @override
  String get kpiListeningTimeInfo =>
      'Change of the listening time of records compared to the previous period. Only devices sharing their listening statistics.';

  @override
  String get kpiAveragePlayInfo =>
      'Average listening time of one play on devices sharing their listening statistics.';

  @override
  String get kpiCompletedInfo =>
      'Share of the plays that ran to the end of the record.';

  @override
  String get kpiSkippedInfo =>
      'Share of the plays that were skipped to the next title.';

  @override
  String get kpiListenersInfo =>
      'Average number of different devices per day that streamed something, records and livestreams together. A device counts once per day. The server counts all of them itself.';

  @override
  String get kpiDistinctRecordsInfo =>
      'Share of the catalogue that was played. Only devices sharing their listening statistics, the real share can be higher.';

  @override
  String get kpiLivestreamTimeInfo =>
      'Total time clients listened to livestreams. The server measures it itself every minute.';

  @override
  String get kpiTopTenShareInfo =>
      'Share of the plays that falls on the ten most played records. High means the same records are played again and again.';

  @override
  String get kpiDiscoveredInfo =>
      'Share of the played records, which were played for the first time in this period since statistics exist. Only devices sharing their listening statistics.';

  @override
  String get livestreamServerTooOld =>
      'Livestreams need Media 4.1.0 or newer. Please update the server to edit livestreams.';

  @override
  String get livestreamStart => 'Start livestream';

  @override
  String get livestreamStop => 'Stop livestream';

  @override
  String livestreamListenersInfo(int listeners, int fallback) {
    String _temp0 = intl.Intl.pluralLogic(
      listeners,
      locale: localeName,
      other: '$listeners listeners',
      one: '1 listener',
    );
    return '$_temp0, $fallback of them over HLS';
  }

  @override
  String get livestreamStateOnline => 'Live';

  @override
  String get livestreamStateStandby => 'Ready';

  @override
  String get livestreamStateConnecting => 'Connecting';

  @override
  String get livestreamStateSourceLost => 'Source lost';

  @override
  String get livestreamStateError => 'Error';

  @override
  String get livestreamStateStopped => 'Stopped';

  @override
  String get livestreamStateOffline => 'Offline';

  @override
  String get livestreamStateWaitingForSender => 'Waiting for sender';

  @override
  String get livestreamWaitingForSenderHint =>
      'The livestream is ready, but the sender is not connected yet. After a stop, OBS tries again only after a growing pause of up to a minute. Stop the stream in OBS and start it again, then the livestream is live at once.';

  @override
  String get livestreamSource => 'Source';

  @override
  String get livestreamSourceType => 'Where does the sound come from?';

  @override
  String get livestreamTypeHttpPull => 'Internet radio / Icecast / HLS';

  @override
  String get livestreamTypeLocalInput =>
      'Sound card / mixing desk at the server';

  @override
  String get livestreamTypeVirtualInput => 'Virtual sound card at the server';

  @override
  String get livestreamTypeChannelServer => 'Channel of a channel server';

  @override
  String get livestreamTypeWebRtcPull => 'WebRTC source (WHEP)';

  @override
  String get livestreamTypeWebRtcPush => 'OBS / browser / encoder (WHIP)';

  @override
  String get livestreamTypeRtspSrtPull => 'Pull camera / encoder (RTSP, SRT)';

  @override
  String get livestreamTypeRtspSrtRtmpPush =>
      'Encoder sends to MML (RTMP, SRT)';

  @override
  String get livestreamTypeIcecastPush =>
      'Broadcast software sends to MML (Icecast, e.g. BUTT)';

  @override
  String get livestreamHelpHttpPull =>
      'For web radios and streams already running on the internet. You need the stream address.';

  @override
  String get livestreamHelpLocalInput =>
      'For a mixing desk or microphone connected to the server. Choose the sound card and the inputs.';

  @override
  String get livestreamHelpVirtualInput =>
      'For programs on the server playing into a virtual sound card. Choose the sound card and the inputs.';

  @override
  String get livestreamHelpChannelServer =>
      'For channels of a channel server. You need its address and api key, then you choose the channel.';

  @override
  String get livestreamHelpWebRtcPull =>
      'For sources sending with WHEP themselves. You need the WHEP address and maybe a token.';

  @override
  String get livestreamHelpWebRtcPush =>
      'OBS, a browser or an encoder sends to MML with WHIP. After saving you create the credentials under “Sending to MML”.';

  @override
  String get livestreamHelpRtspSrtPull =>
      'For cameras and encoders MML pulls with RTSP or SRT. You need the address and maybe user and password.';

  @override
  String get livestreamHelpRtspSrtRtmpPush =>
      'An encoder sends to MML with RTMP or SRT. After saving you create the credentials under “Sending to MML”.';

  @override
  String get livestreamHelpIcecastPush =>
      'Broadcast software like BUTT or Mixxx sends like to an Icecast server. After saving you create the credentials under “Sending to MML”.';

  @override
  String get livestreamDelayInstant => 'Delay: instant (below 0.2 s).';

  @override
  String get livestreamDelayOneSecond => 'Delay: instant up to 1 s.';

  @override
  String get livestreamDelayBelowOneSecond => 'Delay: below 1 s.';

  @override
  String get livestreamDelayAboutOneSecond => 'Delay: about 1 s.';

  @override
  String get livestreamDelaySource =>
      'Delay: like the source, mostly 2 to 10 s.';

  @override
  String get livestreamUrl => 'Address of the source';

  @override
  String get livestreamChannelServerUrl => 'Address of the channel server';

  @override
  String get livestreamUrlHint =>
      'Credentials in the address are stored encrypted.';

  @override
  String get livestreamHttpWarning =>
      'The credentials are sent unencrypted over http. Use https, if the source supports it.';

  @override
  String get livestreamUsername => 'User';

  @override
  String get livestreamPassword => 'Password';

  @override
  String get livestreamPasswordOrPassphrase => 'Password or SRT passphrase';

  @override
  String get livestreamToken => 'Token';

  @override
  String get livestreamApiKey => 'Api key';

  @override
  String get livestreamHeaderName => 'Header of the token';

  @override
  String get livestreamHeaderNameHint =>
      'Leave empty to send the token as bearer token.';

  @override
  String get livestreamQueryName => 'Query parameter of the token';

  @override
  String get livestreamSecretStored => 'Stored. Leave empty to keep it.';

  @override
  String get livestreamRemoveSecret => 'Remove stored credentials';

  @override
  String get livestreamOnDemand => 'Connect only on demand';

  @override
  String get livestreamOnDemandHint =>
      'The source is connected when somebody listens and disconnected 30 s after the last listener.';

  @override
  String get livestreamDevice => 'Sound card';

  @override
  String get livestreamNoDevices =>
      'No sound card is passed into the server. See the documentation about sound cards in the Media container.';

  @override
  String get livestreamNoVirtualDevices =>
      'No sound server (PulseAudio or PipeWire) is reachable for Media. See the documentation about virtual sound cards in the Media container.';

  @override
  String get livestreamInputs => 'Inputs';

  @override
  String livestreamInputMono(Object input) {
    return 'Input $input (mono)';
  }

  @override
  String livestreamInputStereo(Object first, Object second) {
    return 'Inputs $first+$second (stereo)';
  }

  @override
  String get livestreamChannel => 'Channel';

  @override
  String get livestreamChannelsLoading => 'Loading channels …';

  @override
  String get livestreamNoChannels => 'The channel server has no channels.';

  @override
  String get livestreamChannelMissing =>
      'This channel no longer exists on the channel server. Please choose another one.';

  @override
  String get livestreamUnknownChannel =>
      'The channel server does not know the chosen channel.';

  @override
  String get livestreamReasonChannelNotLive =>
      'The channel is not sending right now. As soon as it sends, the livestream goes online.';

  @override
  String get livestreamSecretReenter =>
      'Please enter it again for the changed address or kind.';

  @override
  String get livestreamRemoveSecretConfirm =>
      'Remove the stored credentials now? The source is then connected without credentials until new ones are saved.';

  @override
  String get livestreamKind => 'Kind';

  @override
  String get livestreamKindAudio => 'Audio only';

  @override
  String get livestreamKindVideo => 'Video with audio';

  @override
  String get livestreamAudio => 'Audio';

  @override
  String get livestreamVideo => 'Video';

  @override
  String livestreamListening(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listening',
      one: '1 listening',
    );
    return '$_temp0';
  }

  @override
  String get livestreamLiveBadge => 'LIVE';

  @override
  String get livestreamTest => 'Test connection';

  @override
  String get livestreamTestOk => 'The source works.';

  @override
  String get livestreamInvalidUrl =>
      'Please enter a valid address, e.g. https://radio.example.com/stream.';

  @override
  String get livestreamForbiddenHost =>
      'This address is not allowed, e.g. because it points to the server itself.';

  @override
  String get livestreamNoDevice => 'Please choose a sound card of the server.';

  @override
  String get livestreamInvalidInputs =>
      'The sound card does not have these inputs.';

  @override
  String get livestreamNoChannel => 'Please choose a channel.';

  @override
  String get livestreamInvalidTokenName =>
      'Header or query parameter, not both, and only letters, digits and -.';

  @override
  String get livestreamNotTestable =>
      'This source can not be tested, because it sends to MML itself.';

  @override
  String get livestreamSourceUnreachable => 'Source not reachable.';

  @override
  String get livestreamSourceUnauthorized =>
      'The source rejects the credentials.';

  @override
  String get livestreamInvalidResponse =>
      'The source sends a format, which is not supported.';

  @override
  String livestreamReasonHostNotFound(String host) {
    return 'The server “$host” was not found. Check the address for typos.';
  }

  @override
  String livestreamReasonConnectionRefused(String host) {
    return '“$host” refuses the connection. Check the port and whether the source is sending.';
  }

  @override
  String livestreamReasonHostUnreachable(String host) {
    return '“$host” can not be reached from the server. Check whether the server reaches the network of the source.';
  }

  @override
  String livestreamReasonTimeout(String host) {
    return '“$host” did not answer within 10 seconds. A firewall blocks the connection or the source is overloaded.';
  }

  @override
  String livestreamReasonTlsFailed(String host) {
    return 'The encrypted connection to “$host” failed, mostly because of an invalid or expired certificate.';
  }

  @override
  String livestreamReasonHttpError(int status) {
    return 'The source answers with the error $status. With 404 the path is wrong, with 5xx the source has a problem.';
  }

  @override
  String get livestreamReasonTooManyRedirects =>
      'The source redirects too often. Enter the address, at which the stream runs directly.';

  @override
  String get livestreamReasonForbiddenTarget =>
      'The source points to an address, which the server may not connect, e.g. an internal network of the server.';

  @override
  String livestreamReasonUnsupportedFormat(String contentType) {
    return 'The source sends “$contentType” instead of audio or video. The address probably points to a web page instead of the stream.';
  }

  @override
  String livestreamReasonNotAPlaylist(String contentType) {
    return 'The address has no HLS playlist (.m3u8), but “$contentType”.';
  }

  @override
  String get livestreamReasonEmptyResponse =>
      'The source answers without content. It is not sending right now.';

  @override
  String get livestreamUnknownError => 'Unknown error. Please try again.';

  @override
  String get livestreamMigrated =>
      'This livestream was taken over. Please enter the credentials of the source again and save.';

  @override
  String get livestreamPush => 'Sending to MML';

  @override
  String get livestreamPushSaveFirst =>
      'Save the livestream, then you can create credentials for sending here.';

  @override
  String get livestreamSourceSaveFirst =>
      'The changes to the source are not saved yet. Starting and listening use the saved source, so save first. \"Test connection\" already checks the entered data.';

  @override
  String get livestreamSaveKeepOpen => 'Save';

  @override
  String get livestreamSaveKeepOpenHint =>
      'Saves the livestream without closing the dialog.';

  @override
  String get livestreamPushNone => 'No credentials for sending yet.';

  @override
  String get livestreamPushExists => 'Credentials for sending exist.';

  @override
  String get livestreamPushCredentials => 'Credentials';

  @override
  String get livestreamPushCredentialsInfo =>
      'The password is only shown when it is created. New credentials replace the previous ones.';

  @override
  String get livestreamPushAddresses => 'Address in the sending program';

  @override
  String get livestreamPushCreate => 'Create credentials';

  @override
  String get livestreamPushRecreate => 'Create new credentials';

  @override
  String get livestreamPushRemove => 'Remove credentials';

  @override
  String get livestreamPushShownOnce =>
      'The password is only shown now. Copy it into your broadcast software.';

  @override
  String get livestreamPushUser => 'User';

  @override
  String get livestreamPushPassword => 'Password';

  @override
  String get livestreamPasswordPlaceholder => '<password>';

  @override
  String get livestreamObs => 'OBS (WHIP)';

  @override
  String get livestreamObsHint =>
      'In OBS: Settings → Stream → service \"WHIP\", server = this address, bearer token = password. Switch off DTX in the encoder, otherwise the delay grows after silence.';

  @override
  String get livestreamButt => 'BUTT / Icecast';

  @override
  String get livestreamButtHint =>
      'Server type Icecast, address and port from this address, mount ingest/<id>, user source, password as above, TLS on.';

  @override
  String get livestreamRtmp => 'RTMP';

  @override
  String get livestreamSrt => 'SRT';

  @override
  String get livestreamNoIngest =>
      'Nothing is switched on for this way on the server. RTMP and SRT are switched on in the deployment.';

  @override
  String get livestreamDiagnostics => 'State';

  @override
  String livestreamRestarts(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count restarts today',
      one: '1 restart today',
      zero: 'No restarts today',
    );
    return '$_temp0';
  }

  @override
  String get livestreamLastError => 'Last error';

  @override
  String get livestreamPreviewListen => 'Listen';

  @override
  String get livestreamPreviewWatch => 'Watch';

  @override
  String get livestreamPreviewStop => 'Stop listening';

  @override
  String get livestreamPreviewOffline =>
      'The livestream does not send at the moment.';

  @override
  String get livestreamPreviewFailed => 'No connection to the livestream.';

  @override
  String get livestreamPreviewUnavailable =>
      'Listening is not possible on this system. The level shows, whether sound arrives.';

  @override
  String get statisticsLivestreams => 'Livestreams';

  @override
  String get livestreamPeak => 'Peak';

  @override
  String get livestreamAverageListeners => 'Ø at once';

  @override
  String get livestreamClientsPerDay => 'Ø devices per day';

  @override
  String get livestreamTimePerClient => 'Ø listening time per device and day';

  @override
  String get livestreamHlsShare => 'HLS share';

  @override
  String get livestreamAvailability => 'Availability';

  @override
  String get livestreamDeleted => 'Deleted livestream';

  @override
  String durationDaysDecimal(Object days) {
    return '$days days';
  }

  @override
  String get statisticsClients => 'Devices';

  @override
  String get statisticsOverview => 'Overview';

  @override
  String get statisticsListening => 'Listening';

  @override
  String get clientsCourse => 'Devices over time';

  @override
  String get clientsChanges => 'Registered and deleted';

  @override
  String get clientsTotal => 'Registered devices';

  @override
  String get clientsTotalInfo => 'All devices, which are registered now.';

  @override
  String get clientsActive => 'Active devices';

  @override
  String clientsActiveInfo(int days) {
    return 'Devices, which contacted the server within the last $days days.';
  }

  @override
  String get clientsActivePerDay => 'Active on the day';

  @override
  String get clientsRegistered => 'Newly registered';

  @override
  String get clientsRegisteredInfo => 'Devices registered in the period.';

  @override
  String get clientsDeleted => 'Deleted';

  @override
  String get clientsDeletedInfo =>
      'Devices deleted in the period, by the administrator or by removing the registration in the app.';

  @override
  String clientsDeletedNote(int admin, int client) {
    return '$admin administrator, $client themselves';
  }

  @override
  String get clientsDeletedByAdmin => 'Deleted by the administrator';

  @override
  String get clientsDeletedByClient => 'Registration removed in the app';

  @override
  String clientsCountedSince(String date) {
    return 'Deletions and active devices per day are counted since $date.';
  }

  @override
  String get clientsCountedSinceUnknown =>
      'Deletions and active devices per day are counted from now on.';

  @override
  String get aiNavigation => 'AI';

  @override
  String get aiProcessing => 'AI processing';

  @override
  String get aiProcessingInfo => 'Set models, titles and semantic search';

  @override
  String get aiEnabled => 'Use AI features';

  @override
  String get aiEnabledInfo =>
      'Transcription, preparation, suggestions and semantic search. Audio and text are sent to the configured endpoints.';

  @override
  String get aiTitleGeneration => 'Generate titles';

  @override
  String get aiTitleGenerationInfo =>
      'For files without title, with at most 7 words from the content instead of the file name.';

  @override
  String get aiTranscription => 'Transcription';

  @override
  String get aiPreparation => 'Preparation';

  @override
  String get aiSemanticSearch => 'Semantic search';

  @override
  String get aiSharedApi => 'Shared endpoint';

  @override
  String get aiSharedApiInfo =>
      'Endpoint and API key are used for all areas without an own endpoint. The models are chosen in each area.';

  @override
  String get aiSharedApiHint =>
      'Leave empty to use the shared endpoint from “General”.';

  @override
  String get aiEndpoint => 'Endpoint (base URL)';

  @override
  String get aiEndpointHint =>
      'OpenAI compatible, e.g. http://192.168.1.5:8000';

  @override
  String get aiModel => 'Model';

  @override
  String get aiApiKey => 'API key';

  @override
  String get aiApiKeyStored => 'Stored – leave empty to keep it';

  @override
  String get aiRemoveKey => 'Remove API key';

  @override
  String get aiLanguage => 'Language (optional, e.g. en)';

  @override
  String get aiContextTokens => 'Context window (tokens)';

  @override
  String get aiContextTokensInfo =>
      'Size of the context window of the model. Long recordings are prepared in parts that fit, without cutting off any text.';

  @override
  String get aiReasoning => 'Reasoning';

  @override
  String get aiReasoningDefault => 'Model default';

  @override
  String get aiReasoningEffort => 'Effort level';

  @override
  String get aiReasoningToggle => 'Thinking on/off';

  @override
  String get aiReasoningEnabled => 'Enable thinking';

  @override
  String get aiReasoningInfo =>
      'Not every model supports every level. The connection test checks the entered setting.';

  @override
  String get aiSemanticThreshold => 'Minimum similarity';

  @override
  String get aiVectorStoreMissing =>
      'The database offers no pgvector. The semantic search is not available.';

  @override
  String get aiTest => 'Test connection';

  @override
  String get aiTestInfo => 'Tests the entered values without saving them.';

  @override
  String get aiTestSuccess => 'Connection successful';

  @override
  String aiTestRateLimited(String message) {
    return 'Reachable, but the provider is limiting requests right now: $message';
  }

  @override
  String aiTestFailed(String message) {
    return 'Connection failed: $message';
  }

  @override
  String get aiInvalidUrl =>
      'Please enter an http or https URL of a server. localhost and the services of MML are not allowed.';

  @override
  String get aiInvalidLanguage =>
      'Please enter a language code of 2–3 lower case letters';

  @override
  String get aiGenres => 'Genres';

  @override
  String get aiTemplates => 'Templates';

  @override
  String get aiJobs => 'Jobs';

  @override
  String get aiWithoutGenre => 'Without genre';

  @override
  String get aiTranscribe => 'Transcribe';

  @override
  String get aiNoPrompt => 'Transcribe only';

  @override
  String get aiCustomPrompt => 'Custom prompt';

  @override
  String get aiTemplateName => 'Name';

  @override
  String get aiPrompt => 'Prompt';

  @override
  String get aiBuiltIn => 'Built-in';

  @override
  String get aiAddTemplate => 'Create template';

  @override
  String get aiEditTemplate => 'Edit template';

  @override
  String get aiEditGenre => 'Edit genre';

  @override
  String get showInstance => 'Show instance';

  @override
  String get createRule => 'Create rule';

  @override
  String get editIncomingRule => 'Edit incoming rule';

  @override
  String get editOutgoingRule => 'Edit outgoing rule';

  @override
  String get aiShowTemplate => 'Show template';

  @override
  String get aiBackfill => 'Process existing records';

  @override
  String aiBackfillDone(int count) {
    return '$count records are processed';
  }

  @override
  String get aiFailedOnly => 'Failed only';

  @override
  String get aiStepTranscribe => 'Transcription';

  @override
  String get aiStepPrepare => 'Preparation';

  @override
  String get aiStepTitle => 'Title';

  @override
  String get aiStepEmbed => 'Search index';

  @override
  String get aiJobRunning => 'Running';

  @override
  String get aiJobFailed => 'Failed';

  @override
  String get aiJobPending => 'Waiting';

  @override
  String get aiJobRetrying => 'Retrying';

  @override
  String get aiJobStateFilter => 'State';

  @override
  String get aiJobStepFilter => 'Step';

  @override
  String get aiRetry => 'Retry';

  @override
  String get transcript => 'Transcript';

  @override
  String get transcriptPrepared => 'Prepared';

  @override
  String get transcriptRaw => 'Original';

  @override
  String get transcriptEdited => 'Edited by an admin';

  @override
  String get transcriptNone =>
      'No transcript yet. You can enter it yourself or have the record processed.';

  @override
  String get transcriptReprocess => 'Process again';

  @override
  String get transcriptReprocessQuestion =>
      'Create the transcript again? Your changes of the transcript are replaced.';

  @override
  String get transcriptReprocessStarted => 'The record is processed again';

  @override
  String get aiInvalidContext =>
      'Please enter a number between 2048 and 2000000';

  @override
  String get aiInvalidThreshold => 'Please enter a value between 0.05 and 0.95';

  @override
  String get aiRequired => 'Please enter a text';

  @override
  String get aiSummarize => 'Summarize text';

  @override
  String get aiSummarizeInfo =>
      'Off: the whole text is kept and only structured and corrected, e.g. lyrics and poems. It is checked that nothing is missing or repeated. On: the text is condensed, e.g. a speech into a summary, common thread and quotes; long recordings result in one summary.';

  @override
  String get aiNotTranscribed => 'Not transcribed';

  @override
  String aiAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count failed attempts',
      one: '1 failed attempt',
    );
    return '$_temp0';
  }

  @override
  String get aiDeleteTemplatesQuestion =>
      'Delete the selected templates? Genres using them are only transcribed afterwards.';

  @override
  String get transcriptExportPdf => 'Export as PDF';

  @override
  String get transcriptExported => 'Transcript saved';

  @override
  String get aiCancelJob => 'Cancel job';

  @override
  String get transcribe => 'Transcribe';

  @override
  String transcribeQuestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Transcribe and prepare the $count selected records? Existing transcripts are replaced unless an admin changed them.',
      one:
          'Transcribe and prepare the selected record? An existing transcript is replaced unless an admin changed it.',
    );
    return '$_temp0';
  }

  @override
  String transcribeStarted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records are transcribed',
      one: '1 record is transcribed',
    );
    return '$_temp0';
  }

  @override
  String get similarRecords => 'Similar records';

  @override
  String get noSimilarRecords => 'No similar records found';

  @override
  String get aiParallelProcessing => 'Transcribe and prepare in parallel';

  @override
  String get aiParallelProcessingInfo =>
      'Only switch it on if transcription and chat model do not share one GPU, otherwise they slow each other down.';

  @override
  String get aiStagedProcessing => 'Process step by step';

  @override
  String get aiStagedProcessingInfo =>
      'Transcribes all waiting records first and then prepares them. Useful if a local server cannot keep all models in memory at once.';

  @override
  String get excludeSelectionDescription =>
      'Invert: show entries matching none of the selected values';

  @override
  String excludedTag(String label) {
    return 'Not $label';
  }

  @override
  String get roles => 'Roles';

  @override
  String get role => 'Role';

  @override
  String get fullAccess => 'Full access';

  @override
  String get fullAccessHint =>
      'Allows everything, including features of future versions.';

  @override
  String permissionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count permissions',
      one: '1 permission',
      zero: 'No permissions',
    );
    return '$_temp0';
  }

  @override
  String get editRole => 'Edit role';

  @override
  String get createRole => 'Create role';

  @override
  String get roleName => 'Name of the role';

  @override
  String get invalidRoleName => 'Please enter a name.';

  @override
  String get permissionAreaTranscripts => 'Transcripts';

  @override
  String get permissionAreaShareRules => 'Share rules';

  @override
  String get permissionAreaFederationPeers => 'Synchronization – instances';

  @override
  String get permissionAreaFederationInvitations =>
      'Synchronization – invitations';

  @override
  String get permissionAreaFederationRules => 'Synchronization – rules';

  @override
  String get permissionAreaFederationAudit => 'Synchronization – audit log';

  @override
  String get permissionAreaAiJobs => 'AI – jobs';

  @override
  String get permissionAreaAiTemplates => 'AI – templates';

  @override
  String get permissionAreaAiGenres => 'AI – genres';

  @override
  String get permissionAreaSettings => 'Change global settings';

  @override
  String get permissionView => 'View';

  @override
  String get permissionCreate => 'Create';

  @override
  String get permissionEdit => 'Edit';

  @override
  String get permissionDelete => 'Delete';

  @override
  String get permissionUpload => 'Upload';

  @override
  String get permissionAssignGroups => 'Assign groups';

  @override
  String get permissionLock => 'Lock';

  @override
  String get permissionSync => 'Synchronize';

  @override
  String get permissionExport => 'Export';

  @override
  String get permissionRegister => 'Register';

  @override
  String get permissionStatistics => 'View statistics';

  @override
  String get permissionControl => 'Start and stop';

  @override
  String get permissionCredentials => 'Manage credentials';

  @override
  String get permissionApprove => 'Approve or reject requests';

  @override
  String get permissionUnlink => 'Unlink';

  @override
  String get permissionAddress => 'Change address';

  @override
  String get permissionStart => 'Start';

  @override
  String get permissionCancel => 'Cancel';

  @override
  String get permissionReprocess => 'Process again';

  @override
  String get permissionAssignRoles => 'Assign roles';

  @override
  String get permissionSettingsCompression => 'Compression';

  @override
  String get permissionSettingsAi => 'AI';

  @override
  String get permissionSettingsStorage => 'Storage';

  @override
  String get errorSelfDelete => 'You cannot delete your own account.';

  @override
  String get errorOwnRoles => 'Only another admin can change your own roles.';

  @override
  String get errorLastSuperadmin =>
      'There must always be at least one superadmin.';

  @override
  String get errorSuperadminRequired =>
      'Only a superadmin may grant full access or change admins and roles with full access.';

  @override
  String get errorRoleProtected =>
      'The superadmin role can neither be changed nor deleted.';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get resetPasswordQuestion => 'Reset password?';

  @override
  String get resetPasswordInfo =>
      'The current password becomes invalid and the admin is signed out on all devices. A one-time password is created for the next login.';

  @override
  String get resetPasswordAction => 'Reset';

  @override
  String get oneTimePassword => 'One-time password';

  @override
  String get oneTimePasswordInfo =>
      'Pass the password on to the admin. It is not shown again after closing and has to be changed at the next login.';

  @override
  String get errorOwnPassword =>
      'You can only change your own password with the current one.';

  @override
  String get errorMorePermissions =>
      'The admin has permissions you lack. Only an admin with the same permissions can reset the password.';

  @override
  String get errorMissingPermissions =>
      'The role contains permissions you lack. You can only grant permissions you have yourself.';

  @override
  String permissionRequires(String permissions) {
    return 'Requires: $permissions';
  }

  @override
  String rolesNotAssigned(String names) {
    return 'The roles of $names were not changed, because you may not change them.';
  }

  @override
  String get livestreamFullscreen => 'Full screen';

  @override
  String get livestreamFullscreenExit => 'Leave full screen';

  @override
  String get shareStepOptions => 'Settings';

  @override
  String get shareStepLink => 'Link';

  @override
  String get livestreamPlay => 'Play';

  @override
  String get livestreamPause => 'Pause';

  @override
  String get playOutcome => 'Outcome of plays';

  @override
  String get playOutcomeHint => 'How the plays of the period ended.';

  @override
  String get playCompleted => 'Until the end';

  @override
  String get playSkipped => 'Skipped';

  @override
  String get playAborted => 'Stopped';

  @override
  String get clientsPlatforms => 'Devices by system';

  @override
  String get clientsPlatformsHint =>
      'All registered devices, independent of the period.';

  @override
  String get platformIos => 'iOS';

  @override
  String get platformAndroid => 'Android';

  @override
  String get kpiDiscoveredNote => 'of the played records';

  @override
  String get trendNew => 'new';

  @override
  String get unplayedHint =>
      'Without a reported play. Devices not sharing their listening statistics can still have played them.';

  @override
  String statisticsShared(String share) {
    return 'Plays, listening time and rankings only come from devices sharing their listening statistics (currently $share). They are therefore shown as shares, 100% is the highest value. The server counts all listeners.';
  }

  @override
  String get statisticsSharedUnknown =>
      'Plays, listening time and rankings only come from devices sharing their listening statistics. They are therefore shown as shares, 100% is the highest value. The server counts all listeners.';

  @override
  String get aiSuggestTitle => 'Let the AI find the title';

  @override
  String get aiSuggestingTitle => 'AI is finding the title …';

  @override
  String get aiSuggestLanguage => 'Let the AI detect the language';

  @override
  String get aiSuggestingLanguage => 'AI is detecting the language …';

  @override
  String get aiNoTitleFound => 'The AI could not find a title';

  @override
  String get aiNoLanguageFound => 'The AI could not detect the language';

  @override
  String aiSuggestionFailed(String message) {
    return 'The AI did not answer: $message';
  }

  @override
  String aiModelsFailed(String message) {
    return 'Models could not be loaded: $message';
  }

  @override
  String get aiTitleMode => 'Title from';

  @override
  String get aiTitleModeBeginning => 'Beginning of the text';

  @override
  String get aiTitleModeBeginningInfo =>
      'The first words without punctuation, at most 7, e.g. for songs and poems';

  @override
  String get aiTitleModeContent => 'Content';

  @override
  String get aiTitleModeContentInfo =>
      'The chat model names the topic, e.g. for speeches';

  @override
  String get transcriptProcessing => 'The record is being processed';

  @override
  String get transcriptChangesKept =>
      'The record was processed again. Your unsaved changes of the transcript are kept.';

  @override
  String get catalog => 'Catalog';

  @override
  String get covers => 'Covers';

  @override
  String get trackNumber => 'Track number';

  @override
  String get invalidTrackNumber => 'Enter a number from 0 to 2147483647.';

  @override
  String usageRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String usageShareRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count share rules',
      one: '1 share rule',
    );
    return '$_temp0';
  }

  @override
  String usageSyncRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count synchronization rules',
      one: '1 synchronization rule',
    );
    return '$_temp0';
  }

  @override
  String usageCovers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count default covers',
      one: '1 default cover',
    );
    return '$_temp0';
  }

  @override
  String get usageAi => '1 AI setting';

  @override
  String get usageBitrate => '1 bitrate';

  @override
  String get usageValidation => '1 MP3 tag validation';

  @override
  String usageDefault(String values) {
    return 'Default for $values';
  }

  @override
  String usageGenres(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count genres',
      one: '1 genre',
    );
    return '$_temp0';
  }

  @override
  String usageArtists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artists',
      one: '1 artist',
    );
    return '$_temp0';
  }

  @override
  String usageAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count albums',
      one: '1 album',
    );
    return '$_temp0';
  }

  @override
  String stillUsed(String usage) {
    return 'Cannot be deleted, still assigned: $usage';
  }

  @override
  String get usage => 'Usage';

  @override
  String get usageHidden =>
      'You lack the permission for these assignments, so they are not listed.';

  @override
  String get libraryName => 'Name';

  @override
  String get invalidLibraryName => 'A name is required.';

  @override
  String get createGenre => 'Create genre';

  @override
  String get createArtist => 'Create artist';

  @override
  String get createAlbum => 'Create album';

  @override
  String get libraryNameExists => 'This name already exists.';

  @override
  String get editGenre => 'Edit genre';

  @override
  String get editArtist => 'Edit artist';

  @override
  String get editAlbum => 'Edit album';

  @override
  String get editCover => 'Edit cover';

  @override
  String get createCover => 'Create cover';

  @override
  String get merge => 'Merge';

  @override
  String mergeQuestion(String name) {
    return 'Merge with “$name”?';
  }

  @override
  String mergeMessage(String source, String target, String usage) {
    return '“$target” already exists. All assignments of “$source” change to “$target” ($usage). “$source” is deleted afterwards. This cannot be undone.';
  }

  @override
  String mergeRulesHint(String source, String target) {
    return 'Rules for “$source” then apply to all records of “$target”. More records may be shared or synchronized as a result.';
  }

  @override
  String get coverExists => 'This image is already in the library.';

  @override
  String get mergeCoverQuestion => 'Merge covers?';

  @override
  String mergeCoverMessage(String usage) {
    return 'This image is already in the library. All assignments of this cover change to it ($usage), then this cover is deleted. Other changes in the form are lost. This cannot be undone.';
  }

  @override
  String get coverFromLibrary => 'Choose from library';

  @override
  String get selectCover => 'Choose cover';

  @override
  String get uploadImage => 'Upload image';

  @override
  String get invalidCoverMissing => 'Choose an image.';

  @override
  String get coverDefaultInfo =>
      'Assigned to uploaded records without cover. Genre, artist and album must match, an empty choice always matches.';

  @override
  String get coverWithoutName => 'Without name';

  @override
  String get coverDrop => 'Drop images here to upload them';

  @override
  String coversUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count covers uploaded',
      one: '1 cover uploaded',
    );
    return '$_temp0';
  }

  @override
  String coversSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images already existed or were invalid',
      one: '1 image already existed or was invalid',
    );
    return '$_temp0';
  }

  @override
  String get aiImageInfo =>
      'Creates covers from a description. Without an image API the function is not offered.';

  @override
  String get download => 'Download';

  @override
  String coversDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count covers saved',
      one: '1 cover saved',
    );
    return '$_temp0';
  }

  @override
  String get coverAi => 'Design with AI';

  @override
  String get coverAiDescription => 'Description';

  @override
  String get coverAiInfo =>
      'The AI creates the cover by your description. It is only used after “Apply”.';

  @override
  String get coverAiCreate => 'Design';

  @override
  String get coverAiBusy => 'Creating the cover';

  @override
  String get coverAiApply => 'Apply';

  @override
  String get invalidFilenameFormat =>
      'The format is no valid regular expression.';

  @override
  String selectedStillUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cannot be deleted: $count selected entries are still assigned',
      one: 'Cannot be deleted: 1 selected entry is still assigned',
    );
    return '$_temp0';
  }

  @override
  String get tagUpload => 'Upload raw files';

  @override
  String get tagUploadInfo =>
      'Fill in and upload the recordings without tags of a folder one after another.';

  @override
  String get uploadFilesInfo => 'Upload files, which already have tags.';

  @override
  String get uploadFolderInfo =>
      'Upload all audio files of a folder and its subfolders.';

  @override
  String uploadFormats(String formats) {
    return 'Formats: $formats';
  }

  @override
  String get uploadBack => 'Back to the uploads';

  @override
  String get uploadFileExists => 'The library already contains the file.';

  @override
  String get taggingNew => 'New session';

  @override
  String get taggingSource => 'Source folder';

  @override
  String get taggingSourceMissing => 'Please choose a folder.';

  @override
  String get taggingChooseSource => 'Choose folder';

  @override
  String get taggingDate => 'Date of the records';

  @override
  String get taggingDateFile => 'File date';

  @override
  String get taggingDateSession => 'Session date';

  @override
  String get taggingStart => 'Start';

  @override
  String get taggingOpen => 'Open';

  @override
  String taggingProgress(int done, int total) {
    return '$done of $total processed';
  }

  @override
  String get taggingStateOpen => 'Open';

  @override
  String get taggingStateDone => 'Processed';

  @override
  String get taggingNoSession =>
      'Choose a folder with raw files to tag and upload them.';

  @override
  String taggingFolderFailed(String folder) {
    return 'The folder cannot be read: $folder';
  }

  @override
  String get taggingFinished => 'All files are processed.';

  @override
  String get taggingFileChanged =>
      'The file has changed or is missing. If the recording is finished, please save again.';

  @override
  String get taggingKeep => 'Keep for the session';

  @override
  String get taggingKept => 'Kept for the session';

  @override
  String get taggingTitleAi =>
      'Without a title it is created automatically in the background after the upload.';

  @override
  String get taggingTitleFile => 'Without a title the file name is used.';

  @override
  String get taggingCoverAuto => 'From the library';

  @override
  String get taggingTrackMissing => 'Please enter a number from 1.';

  @override
  String get taggingReopen => 'Mark as open';

  @override
  String get taggingReopenHint =>
      'The file is processed. Choose “Mark as open” in its menu to upload it again.';

  @override
  String get backup => 'Backup';

  @override
  String get backupFolder => 'Backup folder';

  @override
  String get backupStateNotConfigured =>
      'No backup folder is mounted on the server (BACKUP_PATH).';

  @override
  String get backupStateNotConnected => 'Folder found, but not connected yet.';

  @override
  String get backupStateConnected => 'Connected';

  @override
  String get backupStateUnreachable =>
      'The folder does not answer. Records are backed up as soon as it is back.';

  @override
  String get backupStateOtherFolder =>
      'The network drive is not mounted on the server or it is another drive. Nothing is backed up.';

  @override
  String get backupStateAccessDenied =>
      'The server may not write in the folder. Please check the permissions of the folder.';

  @override
  String get backupStateDiskFull => 'The folder has no free space left.';

  @override
  String get backupConnect => 'Connect';

  @override
  String get backupCheck => 'Check';

  @override
  String get backupReplaceTitle => 'Connect another drive?';

  @override
  String get backupReplaceInfo =>
      'Continue, if you changed the drive on purpose. If the NAS is just not mounted, the records would be stored on the server instead of the NAS.';

  @override
  String get backupNames => 'Folders and file names';

  @override
  String get backupNamesInfo => 'Rule by which new files are stored';

  @override
  String get backupPreview => 'Preview';

  @override
  String get backupUseTemplate => 'Use a template';

  @override
  String get backupTemplateDay => 'One folder per day';

  @override
  String get backupTemplateSessions => 'Subfolder per session';

  @override
  String get backupTemplateSession => 'Folder per session';

  @override
  String get backupTemplateSpaces => 'Four-digit year with spaces';

  @override
  String get backupFolders => 'Folders';

  @override
  String backupFolderLevel(int level) {
    return 'Folder $level';
  }

  @override
  String get backupAddLevel => 'Add level';

  @override
  String get backupRemoveLevel => 'Delete level';

  @override
  String get backupFileName => 'File name';

  @override
  String get backupAddPart => 'Add part';

  @override
  String get backupPartMissing => 'Please add at least one part.';

  @override
  String get backupMovePartBack => 'Move left';

  @override
  String get backupMovePartForward => 'Move right';

  @override
  String get backupSimilarNames =>
      'Records of a day easily get the same name. Further ones get a number, e.g. (2).';

  @override
  String get backupNamesLanguage => 'Language of months and weekdays';

  @override
  String get backupPartText => 'Text';

  @override
  String get backupPartYear => 'Year';

  @override
  String get backupPartMonth => 'Month';

  @override
  String get backupPartDay => 'Day';

  @override
  String get backupPartWeekday => 'Weekday';

  @override
  String get backupSession => 'Session';

  @override
  String get backupSessionName => 'Name of the session';

  @override
  String get backupPartFileName => 'Original file name';

  @override
  String get backupFormat => 'Format';

  @override
  String get backupLetterCase => 'Letter case';

  @override
  String get backupCaseOriginal => 'As entered';

  @override
  String get backupCaseUpper => 'Upper case';

  @override
  String get backupCaseLower => 'Lower case';

  @override
  String get backupSpaces => 'Spaces';

  @override
  String get backupSpacesKeep => 'Keep';

  @override
  String get backupSpacesRemove => 'Remove';

  @override
  String backupSpacesReplace(String text) {
    return 'Replace with $text';
  }

  @override
  String get backupFallback => 'If empty';

  @override
  String get backupFallbackInfo => 'Without a text the part is left out.';

  @override
  String get backupInvalidChars =>
      'Not allowed in file names: / \\ : * ? \" < > |';

  @override
  String get backupTextMissing =>
      'Please enter a text, a space is possible as well.';

  @override
  String get backupUpload => 'Back up';

  @override
  String get backupUploadInfo =>
      'As MP3 with tags. The source file is not changed.';

  @override
  String get backupStateSaved => 'Backed up';

  @override
  String get backupStateWaiting => 'Waiting';

  @override
  String get backupStateProblem => 'Problem';

  @override
  String get backupStateNone => 'Not backed up';

  @override
  String backupSavedAt(String date) {
    return 'Backed up on $date';
  }

  @override
  String get backupWaitingInfo => 'Is backed up shortly.';

  @override
  String backupRetryAt(String reason, String date) {
    return '$reason Next attempt: $date';
  }

  @override
  String get backupFileChanged =>
      'The file was changed outside of MML and is no longer updated.';

  @override
  String get backupFileMissing =>
      'The file was deleted or moved in the backup.';

  @override
  String get backupErrorSource => 'The audio file is missing in the library.';

  @override
  String get backupErrorUnreachable => 'The backup folder is not reachable.';

  @override
  String get backupErrorFailed => 'The file could not be written.';

  @override
  String get backupErrorConflict => 'This file name is already used.';

  @override
  String get backupErrorNotFound => 'The file does not exist anymore.';

  @override
  String get backupErrorPath =>
      'Please enter a valid path ending with .mp3, separate folders with /.';

  @override
  String backupRulePath(String path) {
    return 'According to the current rule: $path';
  }

  @override
  String get backupRename => 'Rename';

  @override
  String get backupCreate => 'Create';

  @override
  String get backupPath => 'Path in the backup';

  @override
  String get backupRetry => 'Try again';

  @override
  String get backupOverwrite => 'Replace tags';

  @override
  String get backupLink => 'Link existing file';

  @override
  String get backupUnlinkInfo =>
      'The file stays in the backup, but is no longer updated.';

  @override
  String get backupChooseFile => 'Choose a file of the backup';

  @override
  String get backupChooseFileInfo => 'Shows the backup folder of the server.';

  @override
  String get backupFileLinked => 'Already linked';

  @override
  String get backupFolderUp => 'Parent folder';

  @override
  String get backupFolderEmpty => 'No folders or MP3 files.';

  @override
  String backupSelected(int count) {
    return '$count records are backed up.';
  }

  @override
  String get backupDeleteInfo =>
      'Files in the backup are kept. Records not backed up yet are not backed up anymore.';

  @override
  String backupProblems(int count) {
    return 'Backup: $count records need attention. The filter “Backup” shows them.';
  }

  @override
  String backupDelayed(int count) {
    return 'The backup folder is not reachable for more than a day. $count records are waiting.';
  }

  @override
  String backupWaitingCount(int count) {
    return '$count waiting for backup';
  }

  @override
  String get backupAddHyphen => 'Hyphen -';

  @override
  String get backupAddUnderscore => 'Underscore _';

  @override
  String get backupAddSpace => 'Space';

  @override
  String get backupAddText => 'Own text';

  @override
  String get backupRecordInfo =>
      'As MP3 with tags, which are updated after changes.';

  @override
  String get backupReplacesTags =>
      'Saving replaces the tags of this file. Audio, name and location stay the same.';

  @override
  String get backupResetPath => 'Reset the path';

  @override
  String get backupUse => 'Use the backup';

  @override
  String get backupUseInfo => 'Back up records to a NAS or network folder';

  @override
  String get backupUseOffInfo =>
      'Nothing is backed up. Existing files are kept.';
}
