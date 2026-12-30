// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'admin_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Meine Mediathek Administration';

  @override
  String get serverName => 'Server (Domain:Port)';

  @override
  String get serverNameUnchanged => 'Server (Domain:Port) (unverändert)';

  @override
  String get invalidServerName =>
      'Eine korrekte Serveradresse muss angegeben werden!';

  @override
  String get login => 'Anmelden';

  @override
  String get username => 'Benutzername';

  @override
  String get password => 'Passwort';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get hidePassword => 'Passwort verbergen';

  @override
  String get passwordUnchanged => 'Passwort (unverändert)';

  @override
  String get clientId => 'Client-ID';

  @override
  String get clientIdUnchanged => 'Client-ID (unverändert)';

  @override
  String get appKey => 'App-Schlüssel';

  @override
  String get appKeyUnchanged => 'App-Schlüssel (unverändert)';

  @override
  String get invalidClientId =>
      'Eine korrekte Client-ID muss angegeben werden!';

  @override
  String get invalidAppKey =>
      'Ein korrekter App-Schlüssel muss angegeben werden!';

  @override
  String get invalidUsername => 'Bitte geben Sie Ihren Benutzernamen an!';

  @override
  String get invalidPassword => 'Bitte geben Sie Ihr Passwort an!';

  @override
  String get badCertificate => 'Es ist ein Zertifikatsfehler aufgetreten!';

  @override
  String unexpectedError(String message) {
    return 'Es ist ein unerwarteter Fehler aufgetreten: $message';
  }

  @override
  String get forbidden =>
      'Sie haben nicht die notwendigen Rechte, die Aktion auszuführen!';

  @override
  String get incorrectCredentials => 'Anmeldung fehlgeschlagen!';

  @override
  String get tooManyLogins =>
      'Zu viele Anmeldeversuche. Warte kurz und versuche es dann erneut.';

  @override
  String get approveClient => 'Freigeben';

  @override
  String get approveClientTitle => 'Gerät freigeben';

  @override
  String get rejectClient => 'Ablehnen';

  @override
  String get clientRejected =>
      'Das Gerät wurde abgelehnt oder existiert nicht mehr.';

  @override
  String get clientPending => 'Wartet auf Freigabe';

  @override
  String get decideLater => 'Später entscheiden';

  @override
  String get pendingClientQuestion => 'Gerät noch nicht freigegeben';

  @override
  String get pendingClientInfo =>
      'Das Gerät bekommt keine Daten, bis du es freigibst. Du findest es in der Liste der Geräte. Beim Ablehnen wird es gelöscht.';

  @override
  String get confirmationCode => 'Bestätigungscode';

  @override
  String get codeMatches => 'Stimmt überein';

  @override
  String get codeDiffers => 'Stimmt nicht';

  @override
  String get personChecked => 'Person geprüft';

  @override
  String get codeNotSupported =>
      'Die App des Geräts ist zu alt und zeigt keinen Code. Prüfe, ob du die Person kennst und sie das Gerät gerade registriert.';

  @override
  String get enterCodeHint => 'Gib die 4 Ziffern ein, die das Gerät anzeigt.';

  @override
  String get compareCodeHint => 'Zeigt das Gerät dieselben Ziffern?';

  @override
  String get wrongCode =>
      'Der Code stimmt nicht. Nach 5 falschen Codes wird das Gerät gelöscht.';

  @override
  String get settingsDevicesInfo => 'Registrierung neuer Geräte';

  @override
  String get confirmationOff => 'Aus';

  @override
  String get confirmationCompare => 'Vergleichen';

  @override
  String get confirmationEnter => 'Eintippen';

  @override
  String get confirmationOffInfo => 'Neue Geräte werden ohne Code freigegeben.';

  @override
  String get confirmationCompareInfo =>
      'Gerät und Admin-App zeigen dieselben 4 Ziffern, der Admin vergleicht sie.';

  @override
  String get confirmationEnterInfo =>
      'Nur das Gerät zeigt 4 Ziffern, der Admin tippt sie ein.';

  @override
  String get confirmationOldApps =>
      'Aktualisiere zuerst alle Admin- und Registrierungs-Apps dieses Servers. Versionen vor 4.1.0 können mit dieser Einstellung keine Geräte freigeben.';

  @override
  String get records => 'Aufnahmen';

  @override
  String get adminUsers => 'Admins';

  @override
  String get devices => 'Geräte';

  @override
  String get settings => 'Einstellungen';

  @override
  String get logout => 'Abmelden';

  @override
  String get navLibrary => 'Bibliothek';

  @override
  String get navListeners => 'Hörer';

  @override
  String get navAdministration => 'Verwaltung';

  @override
  String get navOperations => 'Betrieb';

  @override
  String get profile => 'Profil';

  @override
  String get relogin =>
      'Sie wurden automatisch abgemeldet! Bitte melden Sie sich neu an!';

  @override
  String get advanced => 'Erweitert';

  @override
  String get add => 'Hinzufügen';

  @override
  String get remove => 'Löschen';

  @override
  String get open => 'Öffnen';

  @override
  String get select => 'Auswählen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get filter => 'Filter';

  @override
  String get filterByGroup => 'Nach dieser Gruppe filtern';

  @override
  String get removeAllFilters => 'Alle Filter entfernen';

  @override
  String get play => 'Abspielen';

  @override
  String get pause => 'Pause';

  @override
  String get playbackPosition => 'Wiedergabeposition';

  @override
  String get settingsAccount => 'Konto';

  @override
  String get settingsAccountInfo => 'Benutzer, Passwort und Sitzungen';

  @override
  String get settingsAppearance => 'Darstellung & Sprache';

  @override
  String get settingsAppearanceInfo => 'Hell oder dunkel, Farben und Sprache';

  @override
  String get settingsRecordsInfo => 'Darstellung der Aufnahmenliste';

  @override
  String get groupingInfo =>
      'Wonach die Aufnahmen in der Liste gruppiert werden';

  @override
  String get groupAlbumFirst => 'Album vor dem Datum zeigen';

  @override
  String get settingsUploadInfo => 'Bitraten, Validierung und Backup';

  @override
  String get settingsShareInfo => 'Standardwerte und eigene Links';

  @override
  String get settingsSyncInfo => 'Aufbewahrung des Audit-Logs';

  @override
  String get settingsAiInfo => 'Verarbeitung durch die KI';

  @override
  String get settingsStatisticsInfo => 'Erfassung und Aufbewahrung';

  @override
  String get settingsStorageInfo => 'Belegung und Warnschwelle';

  @override
  String get settingsCacheInfo => 'Zwischengespeicherte Bilder';

  @override
  String get connectionSettingsInfo =>
      'Adresse und QR-Code zum Verbinden der App';

  @override
  String get sessionsInfo => 'Geräte, auf denen du angemeldet bist';

  @override
  String get defaultBitrateInfo =>
      'Bitrate, mit der neue Aufnahmen komprimiert werden';

  @override
  String get genreBitratesInfo => 'Eigene Bitrate für einzelne Genres';

  @override
  String get uploadValidationInfo =>
      'Welche MP3-Tags beim Hochladen gesetzt sein müssen';

  @override
  String get shareSettingsInfo => 'Gültigkeit und Grenzen geteilter Links';

  @override
  String get shareMyLinksInfo => 'Von dir erstellte Links ansehen und löschen';

  @override
  String get themeModeInfo => 'Hell, dunkel oder wie das System';

  @override
  String get colorsInfo => 'Farbschema der App';

  @override
  String get languageInfo => 'Sprache der Oberfläche';

  @override
  String get statisticsYearsInfo => 'Wie viele Jahre zusammengefasst bleiben';

  @override
  String get cacheRemoveTimeInfo =>
      'Wie lange Bilder zwischengespeichert bleiben';

  @override
  String get licensesInfo => 'Lizenzen der verwendeten Pakete';

  @override
  String get versionInfo => 'Version der Admin-App';

  @override
  String get noSettingsFound => 'Keine passende Einstellung';

  @override
  String get shortcuts => 'Tastenkürzel';

  @override
  String get shortcutsInfo => 'Bedienung per Tastatur';

  @override
  String get shortcutSearch => 'Suche fokussieren';

  @override
  String get shortcutSettings => 'Einstellungen öffnen';

  @override
  String get shortcutSave => 'Formular speichern';

  @override
  String get shortcutClose => 'Formular schließen';

  @override
  String get shortcutReload => 'Liste neu laden';

  @override
  String get keyControl => 'Strg';

  @override
  String get keyDelete => 'Entf';

  @override
  String get addGroup => 'Gruppe';

  @override
  String get cover => 'Cover';

  @override
  String get enlargeCover => 'Cover vergrößern';

  @override
  String get enlargeQrCode => 'QR-Code vergrößern';

  @override
  String stepOf(int step, int count) {
    return 'Schritt $step von $count';
  }

  @override
  String uploadRunning(int count, int percent) {
    return '$count laufen · $percent %';
  }

  @override
  String get uploadDone => 'Uploads fertig';

  @override
  String get registerStepScan => 'Scannen';

  @override
  String get registerStepConfirm => 'Validierung';

  @override
  String get registerStepCheck => 'Ähnliche prüfen';

  @override
  String get registerStepData => 'Gerät benennen';

  @override
  String get registerStepDone => 'Registriert';

  @override
  String get deleteQuestion => 'Endgültig löschen?';

  @override
  String get saveNow => 'Jetzt speichern';

  @override
  String get stepBack => 'Zurück';

  @override
  String get uploadNavigation => 'Upload';

  @override
  String get uploads => 'Uploads';

  @override
  String get uploadStart => 'Hochladen';

  @override
  String get uploadDrop => 'Audiodateien oder Ordner hier ablegen';

  @override
  String uploadUnsupported(Object files) {
    return 'Format wird nicht unterstützt, übersprungen: $files';
  }

  @override
  String get uploadQueueEmpty => 'Noch keine Uploads.';

  @override
  String get uploadCancel => 'Upload abbrechen';

  @override
  String get uploadClear => 'Erledigte entfernen';

  @override
  String get uploadOpen => 'Upload-Seite öffnen';

  @override
  String uploadProgress(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String get uploadFileTooLarge => 'Datei ist zu groß.';

  @override
  String get uploadStateWaiting => 'Wartet';

  @override
  String get uploadStateUploading => 'Wird hochgeladen';

  @override
  String get uploadStateDone => 'Hochgeladen';

  @override
  String get uploadStateInvalid => 'Ungültig';

  @override
  String get uploadStateFailed => 'Fehlgeschlagen';

  @override
  String get uploadStateCancelled => 'Abgebrochen';

  @override
  String updateAvailable(String version) {
    return 'Update $version verfügbar';
  }

  @override
  String selectedCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String get saved => 'Gespeichert';

  @override
  String get discardChanges => 'Änderungen verwerfen?';

  @override
  String get discardChangesInfo =>
      'Die Änderungen in diesem Formular wurden noch nicht gespeichert.';

  @override
  String get discard => 'Verwerfen';

  @override
  String get apply => 'Anwenden';

  @override
  String get requiredHint => '* Pflichtfeld';

  @override
  String get grouping => 'Gruppieren';

  @override
  String get groupingDateAlbum => 'Datum + Album';

  @override
  String get groupingDate => 'Datum';

  @override
  String get groupingNone => 'Keine';

  @override
  String get groupingAlbum => 'Album';

  @override
  String get groupingArtist => 'Interpret';

  @override
  String get groupingGenre => 'Genre';

  @override
  String get groupingMonth => 'Monat';

  @override
  String get groupingYear => 'Jahr';

  @override
  String get groupingLanguage => 'Sprache';

  @override
  String get withoutAlbum => 'Ohne Album';

  @override
  String get withoutArtist => 'Ohne Interpret';

  @override
  String get withoutGenre => 'Ohne Genre';

  @override
  String get withoutLanguage => 'Ohne Sprache';

  @override
  String get shortcutNew => 'Neu anlegen';

  @override
  String get shortcutDelete => 'Löschen (mit Rückfrage)';

  @override
  String get shortcutMove => 'Zeile wählen';

  @override
  String get shortcutOpen => 'Zeile öffnen';

  @override
  String get shortcutArea => 'Bereich öffnen';

  @override
  String get shortcutsGeneral => 'Allgemein';

  @override
  String get shortcutsList => 'Listen';

  @override
  String get shortcutsForm => 'Formular';

  @override
  String get moreActions => 'Weitere Aktionen';

  @override
  String get settingsInfo => 'Version und Lizenzen';

  @override
  String get general => 'Allgemein';

  @override
  String get next => 'Weiter';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get secretStored => 'Gespeichert';

  @override
  String get transcriptSave => 'Transkript speichern';

  @override
  String get transcriptSaved => 'Transkript gespeichert';

  @override
  String get transcriptTimed => 'Mit Zeiten';

  @override
  String get transcriptSeek => 'Ab hier abspielen';

  @override
  String get search => 'Suchen';

  @override
  String get clearSearch => 'Suche löschen';

  @override
  String get save => 'Speichern';

  @override
  String get noChanges => 'Keine Änderungen';

  @override
  String get confirmAccount =>
      'Bitte aktualisieren Sie Ihr Passwort, um fortzufahren.';

  @override
  String get actualPassword => 'Aktuelles Passwort';

  @override
  String get newPassword => 'Neues Passwort';

  @override
  String get confirmNewPassword => 'Passwort bestätigen';

  @override
  String get invalidConfirmPasswords =>
      'Neues Passwort stimmt mit Überprüfung nicht überein.';

  @override
  String get updatePasswordFailed => 'Passwortaktualisierung fehlgeschlagen!';

  @override
  String get passwordNotChanged =>
      'Das neue Passwort muss sich vom aktuellen unterscheiden.';

  @override
  String get actualUser => 'Aktueller Benutzer';

  @override
  String get changePassword => 'Passwort ändern';

  @override
  String get noData => 'Keine Datensätze wurden gefunden!';

  @override
  String get loadFailed => 'Konnte nicht geladen werden.';

  @override
  String get reload => 'Neu laden';

  @override
  String get folderUp => 'Eine Ebene höher';

  @override
  String get fastActions => 'Schnellbearbeitung';

  @override
  String get editClient => 'Gerät bearbeiten';

  @override
  String get registerClient => 'Gerät registrieren';

  @override
  String get displayName => 'Name';

  @override
  String get invalidDisplayName => 'Bitte geben Sie einen Namen an!';

  @override
  String get deleteConfirmation =>
      'Möchten Sie tatsächlich die gewählten Datensätze löschen?';

  @override
  String get yes => 'Ja';

  @override
  String get createUser => 'Admin erstellen';

  @override
  String get editUser => 'Admin bearbeiten';

  @override
  String get notFound => 'Der aufgerufene Datensatz wurde nicht gefunden!';

  @override
  String get retrieveTokenFailed => 'Es konnte kein Token geladen werden!';

  @override
  String get connectingToServer => 'Verbindung zum Server wird aufgebaut …';

  @override
  String get invalidDeviceName => 'Bitte geben Sie eine Gerätebezeichnung an!';

  @override
  String get deviceName => 'Gerätebezeichnung';

  @override
  String lastTokenRefresh(String date) {
    return 'Letzte Aktivität: $date';
  }

  @override
  String get groups => 'Gruppen';

  @override
  String get groupName => 'Gruppenname';

  @override
  String get createGroup => 'Gruppe erstellen';

  @override
  String get editGroup => 'Gruppe bearbeiten';

  @override
  String get groupIsDefault => 'Standardgruppe';

  @override
  String get groupIsDefaultHint =>
      'Gruppe wird beim Erstellen neuer Geräte automatisch zugewiesen.';

  @override
  String get invalidGroupName => 'Bitte geben Sie einen Namen an!';

  @override
  String get invalidGroupIsDefault =>
      'Bitte legen Sie fest, ob die Gruppe eine Standardgruppe ist!';

  @override
  String get uploading => 'Dateien werden hochgeladen.';

  @override
  String get unknown => 'Unbekannt';

  @override
  String get date => 'Datum';

  @override
  String get artist => 'Interpret';

  @override
  String get genre => 'Genre';

  @override
  String get album => 'Album';

  @override
  String toLargeFile(String fileName) {
    return 'Datei $fileName ist zu groß.';
  }

  @override
  String uploadingFileFailed(String fileName, String error) {
    return 'Beim Hochladen der Datei $fileName ist ein Fehler aufgetreten: $error';
  }

  @override
  String get invalidMp3File => 'Datei ist keine gültige Audiodatei.';

  @override
  String get invalidFileNoContent => 'Datei hat keinen Inhalt.';

  @override
  String get uploadFolder => 'Ordner hochladen';

  @override
  String get uploadFiles => 'Dateien hochladen';

  @override
  String get actualConnectionSettings => 'Aktuelle Verbindungseinstellungen';

  @override
  String get editRecord => 'Aufnahme bearbeiten';

  @override
  String get title => 'Titel';

  @override
  String get invalidTitle => 'Ein Titel muss angegeben werden.';

  @override
  String get uploadFinished => 'Upload abgeschlossen.';

  @override
  String get notUploadedFiles => 'Folgende Dateien wurden nicht hochgeladen.';

  @override
  String get uploadSettings => 'Upload Einstellungen';

  @override
  String get compressionRate => 'Bitrate in kbit/s';

  @override
  String get compressionInfo =>
      'Kompression erfolgt beim nächsten Upload. Bei leerer Bitrate gelten 192 kbit/s.';

  @override
  String get invalidCompressionRate => 'Der Wert muss größer als Null sein.';

  @override
  String get version => 'Version';

  @override
  String get back => 'zurück';

  @override
  String get folder => 'Ordner';

  @override
  String get selectGroups => 'Wählen Sie die Gruppen für die Aufnahmen aus';

  @override
  String get language => 'Sprache';

  @override
  String get defaults => 'Standard';

  @override
  String get editBitrates => 'Bitraten verwalten';

  @override
  String get bitrates => 'Bitraten';

  @override
  String get bitrate => 'Bitrate';

  @override
  String get info => 'Info';

  @override
  String get ok => 'Ok';

  @override
  String get livestreams => 'Livestreams';

  @override
  String get editLivestream => 'Livestream bearbeiten';

  @override
  String get createLivestream => 'Livestream erstellen';

  @override
  String get streamUrl => 'Url zum Livestream';

  @override
  String get streamUrlHint =>
      'Interne Url zum Streaming-Endpunkt: http://<adresse>:<port>';

  @override
  String get similarClients => 'Ähnliche Geräte';

  @override
  String get onlyNew => 'Neu';

  @override
  String get uploadValidation => 'MP3-Tag Validierung';

  @override
  String get uploadValidLanguage => 'Sprache ist gesetzt';

  @override
  String get uploadValidTitle => 'Titel ist gesetzt';

  @override
  String get uploadValidNumber => 'Tracknummer ist gesetzt';

  @override
  String get uploadValidCover => 'Cover ist gesetzt';

  @override
  String get uploadValidArtist => 'Interpret ist gesetzt';

  @override
  String get uploadValidAlbum => 'Album ist gesetzt';

  @override
  String get uploadValidGenre => 'Genre ist gesetzt';

  @override
  String get uploadValidAlbums => 'Gültige Alben';

  @override
  String get uploadValidAlbumInfo =>
      'Bekannte Alben auswählen oder andere eintippen. Ohne Auswahl sind alle Alben gültig.';

  @override
  String get uploadValidGenres => 'Gültige Genres';

  @override
  String get uploadValidGenreInfo =>
      'Bekannte Genres auswählen oder andere eintippen. Ohne Auswahl sind alle Genres gültig.';

  @override
  String get uploadValidFilename => 'Dateinamen Format';

  @override
  String get uploadValidFilenameInfo =>
      'Dateiname muss spezielles Format erfüllen. Regex. Standard keine Begrenzung.';

  @override
  String get uploadInvalidLanguage =>
      'Sprache ist nicht gesetzt oder unbekannt.';

  @override
  String get uploadInvalidAlbum => 'Album ist nicht gesetzt.';

  @override
  String get uploadInvalidAlbums => 'Album ist ungültig.';

  @override
  String get uploadInvalidGenre => 'Genre ist nicht gesetzt.';

  @override
  String get uploadInvalidGenres => 'Genre ist ungültig.';

  @override
  String get uploadInvalidArtist => 'Interpret ist nicht gesetzt.';

  @override
  String get uploadInvalidTitle => 'Titel ist nicht gesetzt.';

  @override
  String get uploadInvalidNumber => 'Tracknummer ist nicht gesetzt.';

  @override
  String get uploadInvalidCover => 'Cover ist nicht verfügbar.';

  @override
  String get uploadInvalidFilenameFormat =>
      'Dateiname entspricht nicht erwartetes Format.';

  @override
  String get uploadValidFailed =>
      'Beim Hochladen ist ein unerwarteter Fehler aufgetreten.';

  @override
  String get doNotValidate => 'Nicht überprüfen';

  @override
  String get validate => 'Überprüfen';

  @override
  String get required => 'Pflichtfeld';

  @override
  String get assignTo => 'Zuordnen';

  @override
  String get selectLoaded => 'Alle geladenen Elemente auswählen';

  @override
  String get makeUndeletable => 'Nicht löschbar';

  @override
  String get lock => 'Sperren';

  @override
  String get newUpdate => 'Update installieren?';

  @override
  String get later => 'Später';

  @override
  String get checkUpdate => 'Neue Funktionen und Verbesserungen prüfen.';

  @override
  String get updateInstall => 'Aktualisieren';

  @override
  String get downloading => 'Herunterladen...';

  @override
  String get updateDownloadFailed =>
      'Download fehlgeschlagen. Versuche es erneut.';

  @override
  String newVersion(String latestVersion) {
    return 'Eine neue Version $latestVersion ist verfügbar.';
  }

  @override
  String oldVersion(String appVersion) {
    return 'Du verwendest derzeit die Version $appVersion.';
  }

  @override
  String get inactive => 'Inaktiv';

  @override
  String get clientOnline => 'Online';

  @override
  String get clientListening => 'Hört gerade';

  @override
  String get cacheSettings => 'Speicherverwaltung';

  @override
  String get cacheRemove => 'Cache löschen';

  @override
  String get cacheRemoveTime => 'Löschen, nach';

  @override
  String get cacheRangeWeek => '1 Woche';

  @override
  String get cacheRangeMonth => '1 Monat';

  @override
  String get cacheRangeYear => '1 Jahr';

  @override
  String get cacheRangeNever => 'Nie';

  @override
  String get cacheCleared => 'Cache wurde erfolgreich gelöscht.';

  @override
  String get cacheClearedFailed => 'Cache konnte nicht gelöscht werden.';

  @override
  String get instance => 'Instanz';

  @override
  String get syncUnsupported =>
      'Der Server unterstützt die Synchronisation nicht. Aktualisiere den Server, um sie zu nutzen.';

  @override
  String get sync => 'Sync';

  @override
  String notOwned(String owner) {
    return 'Eigenschaften können nur von dem Eigentümer \'$owner\' bearbeitet werden.';
  }

  @override
  String get assignAndRemove => 'Daten übernehmen und löschen.';

  @override
  String get assign => 'Daten übernehmen, altes Gerät behalten.';

  @override
  String get assignFailed =>
      'Favoriten und Einstellungen konnten nicht übernommen werden.';

  @override
  String get peers => 'Instanzen';

  @override
  String get invitations => 'Einladungen';

  @override
  String get audit => 'Protokoll';

  @override
  String get approve => 'Annehmen';

  @override
  String get reject => 'Ablehnen';

  @override
  String get close => 'Schließen';

  @override
  String get copy => 'Kopieren';

  @override
  String get copied => 'Kopiert.';

  @override
  String get unlink => 'Registrierung aufheben';

  @override
  String get synchronize => 'Synchronisieren';

  @override
  String get unassigned => 'Nicht zugeordnet';

  @override
  String get recordsOfInstance => 'Aufnahmen von Instanz';

  @override
  String get peerStateRequested => 'Angefragt';

  @override
  String get peerStatePendingApproval => 'Wartet auf Genehmigung';

  @override
  String get peerStateResponsePending => 'Genehmigt, Rückantwort ausstehend';

  @override
  String get peerStateLinked => 'Verknüpft';

  @override
  String get peerStateRejected => 'Abgelehnt';

  @override
  String peerKeysUpdatedAt(String date) {
    return 'Schlüssel zuletzt aktualisiert: $date';
  }

  @override
  String get peerPendingApprovalInfo =>
      'Die Instanz möchte Aufnahmen mit dieser Instanz synchronisieren. Nach dem Annehmen wird der Partner informiert und die Synchronisation gemäß den Regeln aktiviert. Beim Ablehnen wird die Anfrage gelöscht.';

  @override
  String get peerRequestedInfo =>
      'Die Anfrage wurde gesendet und wartet auf die Genehmigung durch den Admin des Partners.';

  @override
  String get peerUrl => 'Adresse des Partners';

  @override
  String get invitationCode => 'Einladungscode';

  @override
  String get requestRegistration => 'Registrierung anfragen';

  @override
  String get requestRegistrationSend => 'Anfragen';

  @override
  String get requestRegistrationInfo =>
      'Gib die HTTPS-Adresse des Partners und den Einladungscode ein, den der Admin des Partners erstellt hat.';

  @override
  String get invitationCreated => 'Einladung erstellt';

  @override
  String invitationInfo(String date) {
    return 'Gib Adresse und Code an den Admin des Partners weiter. Der Code kann einmalig bis $date verwendet werden und wird danach nicht mehr angezeigt.';
  }

  @override
  String invitationExpiresAt(String date) {
    return 'Gültig bis $date';
  }

  @override
  String get outgoingRules => 'Ausgehende Regeln';

  @override
  String get incomingRules => 'Eingehende Regeln';

  @override
  String get outgoingRule => 'Ausgehende Regel';

  @override
  String get incomingRule => 'Eingehende Regel';

  @override
  String get outgoingRulesInfo =>
      'Eigene Aufnahmen, die zu einer Regel passen, werden an den Partner gesendet. Ohne Regel wird nichts gesendet. Regeln gelten nur für neue Aufnahmen oder bei manueller Synchronisation.';

  @override
  String get incomingRulesInfo =>
      'Empfangene Aufnahmen werden den Gruppen der spezifischsten passenden Regel zugeordnet. Ohne passende Regel sind sie nicht zugeordnet.';

  @override
  String get ruleInfo =>
      'Mehrere Werte eines Kriteriums sind mit ODER verknüpft, die Kriterien mit UND. Empfangene Aufnahmen werden über den Namen ohne Groß- und Kleinschreibung zugeordnet.';

  @override
  String get ruleEmptyMatchesAll => 'Leer passt zu allen.';

  @override
  String get ruleMatchesAll => 'Alle Aufnahmen';

  @override
  String get ruleGroups => 'Gruppen für empfangene Aufnahmen';

  @override
  String unlinkTitle(String instance) {
    return 'Registrierung von $instance aufheben';
  }

  @override
  String get unlinkInfo =>
      'Die Synchronisation wird beendet und der Partner wird informiert. Bereits synchronisierte Aufnahmen bleiben erhalten, wenn du sie nicht löschst.';

  @override
  String get unlinkDeleteRecords => 'Synchronisierte Aufnahmen löschen';

  @override
  String unlinkDeleteRecordsInfo(String instance) {
    return 'Alle von $instance empfangenen Aufnahmen werden hier gelöscht, auch gesperrte. $instance wird gebeten, die Aufnahmen dieser Instanz zu löschen.';
  }

  @override
  String unlinkKeepRecordsInfo(String instance) {
    return 'Die von $instance empfangenen Aufnahmen bleiben hier erhalten und können manuell gelöscht werden.';
  }

  @override
  String get unlinkLocally => 'Nur lokal aufheben';

  @override
  String unlinkLocallyInfo(String instance) {
    return '$instance konnte nicht informiert werden. Wenn du die Registrierung nur lokal aufhebst, behält $instance die Registrierung, bis der Admin des Partners sie entfernt.';
  }

  @override
  String unlinkLocallyDeleteInfo(String instance) {
    return '$instance konnte nicht informiert werden. Wenn du die Registrierung nur lokal aufhebst, werden die von $instance empfangenen Aufnahmen hier gelöscht. Die Aufnahmen dieser Instanz bleiben bei $instance erhalten.';
  }

  @override
  String registrationReceived(String instance) {
    return 'Neue Registrierungsanfrage von $instance.';
  }

  @override
  String syncResult(int queued, int skipped) {
    return '$queued Übertragungen eingeplant, $skipped Aufnahmen übersprungen.';
  }

  @override
  String get federationDisabled =>
      'Die Synchronisation ist auf dem Server nicht konfiguriert.';

  @override
  String get federationInvalidUrl =>
      'Die Adresse muss eine gültige HTTPS-Adresse sein.';

  @override
  String get federationRemoteUnreachable => 'Der Partner ist nicht erreichbar.';

  @override
  String get federationRemoteRejected =>
      'Der Partner hat die Anfrage abgelehnt. Prüfe den Einladungscode.';

  @override
  String get federationInvalidDiscovery =>
      'Der Partner liefert ungültige Informationen.';

  @override
  String get federationInstanceConflict =>
      'Eine Instanz mit diesem Namen ist bereits registriert.';

  @override
  String get federationInvalidState =>
      'Die Aktion ist im aktuellen Zustand des Partners nicht möglich.';

  @override
  String get federationInvalidInvitation => 'Der Einladungscode ist ungültig.';

  @override
  String auditRecords(int count) {
    return '$count Aufnahmen';
  }

  @override
  String get auditStatus => 'Status';

  @override
  String get auditSource => 'Quelle';

  @override
  String get auditTarget => 'Ziel';

  @override
  String get auditTransaction => 'Transaktion';

  @override
  String get auditMessage => 'Meldung';

  @override
  String get auditSuccess => 'Erfolgreich';

  @override
  String get auditFailed => 'Fehlgeschlagen';

  @override
  String get auditSkipped => 'Übersprungen';

  @override
  String get auditRegistrationRequested => 'Registrierung angefragt';

  @override
  String get auditRegistrationReceived => 'Registrierungsanfrage erhalten';

  @override
  String get auditRegistrationApproved => 'Registrierung angenommen';

  @override
  String get auditRegistrationRejected => 'Registrierung abgelehnt';

  @override
  String get auditUnlinked => 'Registrierung aufgehoben';

  @override
  String get auditKeysChanged => 'Schlüssel geändert';

  @override
  String get auditRecordPushed => 'Aufnahme gesendet';

  @override
  String get auditRecordReceived => 'Aufnahme empfangen';

  @override
  String get auditRecordUpdated => 'Aufnahme aktualisiert';

  @override
  String get auditRecordDeleted => 'Aufnahme gelöscht';

  @override
  String get auditRecordsRemoved => 'Aufnahmen entfernt';

  @override
  String rejectTitle(String instance) {
    return 'Anfrage von $instance ablehnen';
  }

  @override
  String rejectInfo(String instance) {
    return '$instance wird über die Ablehnung informiert und die Anfrage wird gelöscht. Ist $instance nicht erreichbar, wird die Anfrage trotzdem gelöscht. Für eine neue Anfrage braucht $instance einen neuen Einladungscode.';
  }

  @override
  String get auditNewEntries => 'Neue Einträge – neu laden';

  @override
  String get auditRetention => 'Protokoll aufbewahren';

  @override
  String get auditRetentionInfo =>
      'Ältere Einträge des Synchronisationsprotokolls werden automatisch gelöscht.';

  @override
  String get retentionThreeMonths => '3 Monate';

  @override
  String get retentionSixMonths => '6 Monate';

  @override
  String get invitationAddress => 'Adresse dieser Instanz';

  @override
  String get rules => 'Regeln';

  @override
  String get ruleAllInstances => 'Alle Instanzen';

  @override
  String get ruleEmptyAllInstances =>
      'Leer gilt für alle Instanzen, auch für später verknüpfte.';

  @override
  String get peerNoRules => 'Keine Regel gilt für diese Instanz.';

  @override
  String get peerRulesInfo =>
      'Regeln werden unter Sync → Regeln verwaltet. Auf die Instanz eingegrenzte Regeln haben Vorrang vor Regeln für alle Instanzen.';

  @override
  String approveTitle(String instance) {
    return 'Anfrage von $instance annehmen';
  }

  @override
  String approveInfo(String instance, int count) {
    return '$instance wird informiert und die Synchronisation aktiviert. Ab dann gelten $count ausgehende Regeln für $instance: neue eigene Aufnahmen, die dazu passen, werden an $instance gesendet.';
  }

  @override
  String get ruleSourceGroups => 'Gruppen der Aufnahmen, die gesendet werden';

  @override
  String receivedFrom(String owner) {
    return 'Empfangen von $owner';
  }

  @override
  String get syncState => 'Synchronisation';

  @override
  String get syncStateReceived => 'Empfangen';

  @override
  String get syncStateSent => 'Gesendet';

  @override
  String get syncStateProblem => 'Problem';

  @override
  String get syncStateNone => 'Nicht synchronisiert';

  @override
  String syncProblemWith(String instance) {
    return 'Synchronisation mit $instance fehlgeschlagen';
  }

  @override
  String get syncProblemFailed =>
      'Endgültig fehlgeschlagen. Mit „Synchronisieren“ neu versuchen.';

  @override
  String syncProblemRetry(String date) {
    return 'Nächster Versuch: $date';
  }

  @override
  String syncSentCount(int count) {
    return 'An $count Instanzen gesendet';
  }

  @override
  String syncProblemCount(int count) {
    return '$count Probleme';
  }

  @override
  String get auditResult => 'Ergebnis';

  @override
  String get auditDirection => 'Richtung';

  @override
  String get auditAction => 'Aktion';

  @override
  String get auditIncoming => 'Eingehend';

  @override
  String get auditOutgoing => 'Ausgehend';

  @override
  String get auditFilterReset => 'Filter zurücksetzen';

  @override
  String get auditSelectionClear => 'Auswahl aufheben';

  @override
  String get auditDeleteSelected => 'Ausgewählte löschen';

  @override
  String auditDeleteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge werden gelöscht.',
      one: '1 Eintrag wird gelöscht.',
    );
    return '$_temp0 Fortfahren?';
  }

  @override
  String get auditFilterRemove => 'Filter entfernen';

  @override
  String get invitationNew => 'Neue Einladung';

  @override
  String get invitationNewInfo =>
      'Es wird ein Einladungscode erstellt, mit dem sich eine Partner-Instanz einmalig registrieren kann.';

  @override
  String get create => 'Erstellen';

  @override
  String get auditRecordRemoved => 'Aufnahme nicht mehr vorhanden';

  @override
  String get auditPending => 'Ausstehend';

  @override
  String get invitationValidity => 'Gültigkeit';

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stunden',
      one: '1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String durationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get syncStatePending => 'Wird gesendet';

  @override
  String get auditRecordRevoked => 'Synchronisation aufgehoben';

  @override
  String get auditAddressChanged => 'Adresse geändert';

  @override
  String get federationInvalidPeer =>
      'Eine ausgewählte Instanz ist nicht verknüpft.';

  @override
  String get federationUnknownKeys =>
      'Die Instanz unter der neuen Adresse kann nicht nachweisen, dass sie einen bekannten Schlüssel besitzt. Wurden auch die Schlüssel ersetzt, muss die Verknüpfung aufgehoben und neu angefragt werden.';

  @override
  String get revokeSync => 'Synchronisation aufheben';

  @override
  String get revokeSyncInfo =>
      'Die Aufnahmen werden bei den ausgewählten Instanzen entfernt und bleiben hier erhalten. Sie werden dorthin nicht mehr automatisch oder über Ordner gesendet, bis sie einzeln wieder synchronisiert werden.';

  @override
  String revokeResult(int count) {
    return '$count Entfernungen bei Partnern eingeplant.';
  }

  @override
  String transferPercent(int percent) {
    return '$percent %';
  }

  @override
  String transferWaiting(String date) {
    return 'Wartet bis $date';
  }

  @override
  String get allInstances => 'Alle Instanzen';

  @override
  String get changeAddress => 'Adresse ändern';

  @override
  String changeAddressTitle(String instance) {
    return 'Adresse von $instance ändern';
  }

  @override
  String changeAddressInfo(String instance) {
    return 'Unter der neuen Adresse muss $instance mit demselben Namen erreichbar sein und mit einem bekannten Schlüssel signieren. Offene Übertragungen werden danach sofort wiederholt.';
  }

  @override
  String addressChanged(String instance, String url) {
    return '$instance ist jetzt unter $url erreichbar.';
  }

  @override
  String syncRevokedAt(String date) {
    return 'Synchronisation aufgehoben am $date';
  }

  @override
  String syncPendingCount(int count) {
    return '$count Übertragungen offen';
  }

  @override
  String syncRevokedCount(int count) {
    return 'Bei $count Instanzen aufgehoben';
  }

  @override
  String get changeCover => 'Cover ändern';

  @override
  String get removeCover => 'Cover entfernen';

  @override
  String get invalidCover =>
      'Das Cover muss ein JPEG- oder PNG-Bild sein und darf nicht größer sein, als der Server erlaubt (standardmäßig 8 MB).';

  @override
  String get licenses => 'Lizenzen';

  @override
  String get announcements => 'Mitteilungen';

  @override
  String get createAnnouncement => 'Mitteilung erstellen';

  @override
  String get editAnnouncement => 'Mitteilung bearbeiten';

  @override
  String get announcementsNotSupported =>
      'Der Server unterstützt keine Mitteilungen. Aktualisieren Sie den Server, um Mitteilungen zu verwenden.';

  @override
  String get announcementActive => 'aktiv';

  @override
  String get announcementTargetInfo =>
      'Ohne ausgewählte Gruppen und Geräte wird die Mitteilung allen Geräten angezeigt.';

  @override
  String get message => 'Nachricht';

  @override
  String get invalidMessage => 'Eine Nachricht muss angegeben werden.';

  @override
  String get severity => 'Art';

  @override
  String get severityInfo => 'Information';

  @override
  String get severityMaintenance => 'Wartung';

  @override
  String get severityImportant => 'Wichtig';

  @override
  String get limitPeriod => 'Zeitraum begrenzen';

  @override
  String get limitPeriodInfo =>
      'Die Mitteilung wird nach Ablauf automatisch gelöscht.';

  @override
  String get validUntilDeleted => 'Gültig, bis sie gelöscht wird';

  @override
  String get validFrom => 'Gültig ab';

  @override
  String get validTo => 'Gültig bis';

  @override
  String validFromDate(Object date) {
    return 'ab $date';
  }

  @override
  String validToDate(Object date) {
    return 'bis $date';
  }

  @override
  String get validAlways => 'Unbegrenzt';

  @override
  String get invalidPeriod => 'Das Ende muss nach dem Beginn liegen.';

  @override
  String get noDevicesSelected => 'Keine Geräte ausgewählt';

  @override
  String get share => 'Teilen';

  @override
  String get shareValidFor => 'Gültigkeit';

  @override
  String get shareValid1Hour => '1 Stunde';

  @override
  String get shareValid1Day => '1 Tag';

  @override
  String get shareValid7Days => '7 Tage';

  @override
  String get shareValid30Days => '30 Tage';

  @override
  String get shareValid90Days => '90 Tage';

  @override
  String get shareSingleUse => 'Einmal-Link';

  @override
  String get shareSingleUseHint =>
      'Der Link kann nur einmal zum Herunterladen geöffnet werden.';

  @override
  String get shareAllowListening => 'Anhören im Browser erlauben';

  @override
  String get shareAllowListeningHint =>
      'Empfänger können die Aufnahmen auf der Share-Seite im Browser anhören.';

  @override
  String get shareListening => 'Anhören erlauben';

  @override
  String get shareUseAsDefault =>
      'Als Standard verwenden und beim Teilen nicht mehr fragen';

  @override
  String get shareLinkCreated => 'Share-Link erstellt';

  @override
  String get shareLinkHint =>
      'Wer den Link öffnet, kann die Aufnahmen auch ohne die App herunterladen. Mehrere Aufnahmen werden als ZIP-Archiv bereitgestellt.';

  @override
  String get linkCopied => 'Link kopiert.';

  @override
  String get shareRulesInfo =>
      'Clients der gewählten Gruppen dürfen Aufnahmen teilen, die zur Regel passen. Innerhalb eines Kriteriums genügt ein Treffer, zwischen den Kriterien müssen alle zutreffen. Ohne Regel dürfen Clients nicht teilen.';

  @override
  String get addShareRule => 'Regel erstellen';

  @override
  String get editShareRule => 'Regel bearbeiten';

  @override
  String get shareRuleName => 'Name';

  @override
  String get shareRuleNameHint =>
      'Ohne Namen zeigt die Liste die Genres, Alben und Interpreten der Regel.';

  @override
  String get shareRuleNoGroup => 'Jede Regel braucht mindestens eine Gruppe.';

  @override
  String get shareRuleEmpty =>
      'Jede Regel braucht mindestens ein Genre, Album oder einen Interpreten, oder sie gilt für alle Aufnahmen.';

  @override
  String get shareNotSupported =>
      'Der Server unterstützt kein Teilen. Aktualisieren Sie den Server, um Aufnahmen zu teilen.';

  @override
  String get shareAllRecords => 'Alle Aufnahmen teilen';

  @override
  String get shareAllRecordsInfo =>
      'Clients der Gruppen dürfen alle Aufnahmen teilen, auf die sie Zugriff haben. Genre, Album und Interpret werden dann nicht berücksichtigt.';

  @override
  String get shareSettings => 'Share-Links';

  @override
  String get shareMyLinks => 'Meine aktiven Links';

  @override
  String get shareNoLinks => 'Keine aktiven Links.';

  @override
  String shareLinkRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufnahmen',
      one: '1 Aufnahme',
    );
    return '$_temp0';
  }

  @override
  String shareLinkCreatedAt(String date) {
    return 'Erstellt am $date';
  }

  @override
  String get shareLinkDeleteInfo =>
      'Der Link wird sofort ungültig. Wer ihn bereits erhalten hat, kann nichts mehr herunterladen.';

  @override
  String get shareAdminLinks => 'Meine Links';

  @override
  String get shareClientLinks => 'Links von Clients';

  @override
  String get shareSearchLinks => 'Such-Links';

  @override
  String get shareSearchLinksInfo =>
      'Links zu Suchen enthalten nur ein kurzes Token. Der Server speichert die Filter der Suche, gleiche Suchen erhalten dasselbe Token. Wird ein Link so lange nicht geöffnet, wird er gelöscht und funktioniert nicht mehr.';

  @override
  String get shareSearchLinkRetention => 'Aufbewahren nach dem letzten Öffnen';

  @override
  String get shareUserSettingsAllowed =>
      'Clients wählen die Link-Einstellungen selbst';

  @override
  String get shareUserSettingsInfo =>
      'Aus: Für Links von Clients gelten die folgenden Einstellungen. An: Clients stellen Gültigkeit und Einmal-Link in der App selbst ein.';

  @override
  String shareTooMany(int limit) {
    return 'Ein Link kann höchstens $limit Aufnahmen enthalten. Wählen Sie weniger Aufnahmen oder einen kleineren Ordner aus und erstellen Sie bei Bedarf mehrere Links.';
  }

  @override
  String get sessions => 'Angemeldete Geräte';

  @override
  String get sessionThisDevice => 'Dieses Gerät';

  @override
  String get sessionUnknownDevice => 'Unbekanntes Gerät';

  @override
  String sessionSignedInAt(String date) {
    return 'Angemeldet seit $date';
  }

  @override
  String sessionLastActivity(String date) {
    return 'Zuletzt aktiv am $date';
  }

  @override
  String get sessionEnd => 'Sitzung beenden';

  @override
  String get sessionEndInfo =>
      'Die Sitzung wird beendet. Das Gerät wird spätestens abgemeldet, wenn seine Anmeldung das nächste Mal erneuert wird.';

  @override
  String get logoutAllDevices => 'Auf allen Geräten abmelden';

  @override
  String get logoutAllDevicesInfo =>
      'Alle Sitzungen einschließlich dieser werden beendet. Danach ist auf jedem Gerät eine neue Anmeldung nötig.';

  @override
  String get storage => 'Speicher';

  @override
  String get storageRecords => 'Medien';

  @override
  String get storageData => 'Server & Datenbank';

  @override
  String storageUsage(String used, String total, String percent) {
    return '$used von $total belegt ($percent %)';
  }

  @override
  String get storageWarningThreshold => 'Warnen ab';

  @override
  String get storageWarningThresholdInfo =>
      'Ab dieser Belegung wird ein Hinweis angezeigt, den Speicher zu erweitern.';

  @override
  String storageFull(String name, int percent) {
    return 'Speicher „$name“ ist zu $percent % belegt. Bitte den Speicher erweitern.';
  }

  @override
  String get assignAndRemoveConfirmation =>
      'Gruppen sowie auf dem Server gesicherte Favoriten und Einstellungen werden für das neue Gerät übernommen. Danach wird das alte Gerät gelöscht. Fortfahren?';

  @override
  String get favoritesTransferFailed =>
      'Favoriten und Einstellungen konnten nicht übertragen werden. Das alte Gerät wurde nicht gelöscht.';

  @override
  String get themeMode => 'Modus';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get colors => 'Farben';

  @override
  String get paletteWekode => 'Standard';

  @override
  String get paletteSystem => 'Systemfarben';

  @override
  String get paletteOcean => 'Ozean';

  @override
  String get paletteForest => 'Wald';

  @override
  String get paletteViolet => 'Violett';

  @override
  String get paletteCoral => 'Koralle';

  @override
  String get paletteAmber => 'Bernstein';

  @override
  String get paletteRose => 'Rosé';

  @override
  String get languageSystem => 'Systemsprache';

  @override
  String get display => 'Darstellung';

  @override
  String get paletteSky => 'Himmel';

  @override
  String get paletteIndigo => 'Indigo';

  @override
  String get paletteOlive => 'Olive';

  @override
  String get paletteSun => 'Sonne';

  @override
  String get paletteGraphite => 'Graphit';

  @override
  String get paletteCocoa => 'Kakao';

  @override
  String get statistics => 'Statistik';

  @override
  String get statisticsDisabled =>
      'Statistik ist deaktiviert – in den Einstellungen aktivieren';

  @override
  String get statisticsEnabled => 'Hörstatistik erfassen';

  @override
  String get statisticsEnabledInfo =>
      'Nur anonyme Zähler pro Tag, ohne Zuordnung zu Geräten.';

  @override
  String get statisticsRetentionDays => 'Tagesgenaue Statistik aufbewahren';

  @override
  String get statisticsRetentionDaysInfo =>
      'Danach bleiben nur die Summen pro Jahr.';

  @override
  String get statisticsYears => 'Jahresstatistik aufbewahren';

  @override
  String daysCount(int count) {
    return '$count Tage';
  }

  @override
  String yearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Jahre',
      one: '1 Jahr',
    );
    return '$_temp0';
  }

  @override
  String get periodCustom => 'Zeitraum';

  @override
  String get periodYears => 'Jahre';

  @override
  String get kpiPlays => 'Wiedergaben';

  @override
  String get kpiListeningTime => 'Hördauer';

  @override
  String get kpiAveragePlay => 'Ø pro Wiedergabe';

  @override
  String get kpiCompleted => 'Bis zum Ende gehört';

  @override
  String get kpiSkipped => 'Übersprungen';

  @override
  String get kpiListeners => 'Ø Hörer pro Tag';

  @override
  String get kpiCoverage => 'Katalog gehört';

  @override
  String get kpiLivestreamTime => 'Livestream-Hördauer';

  @override
  String get kpiOnlineNow => 'Gerade online';

  @override
  String kpiListeningNow(int count) {
    return '$count hören gerade';
  }

  @override
  String comparedToPrevious(String change) {
    return '$change zum Vorzeitraum';
  }

  @override
  String get timeline => 'Verlauf';

  @override
  String get topLists => 'Top 10';

  @override
  String get artists => 'Interpreten';

  @override
  String get albums => 'Alben';

  @override
  String get genres => 'Genres';

  @override
  String get languages => 'Sprachen';

  @override
  String get similarTitles => 'Ähnliche Titel';

  @override
  String get metricListeners => 'Ø Hörer';

  @override
  String get metricLivestreamListeners => 'Ø Live-Hörer';

  @override
  String get peakTimes => 'Hörzeiten';

  @override
  String get layoutWeekdayHour => 'Wochentag × Stunde';

  @override
  String get layoutMonthWeekday => 'Monat × Wochentag';

  @override
  String get layoutYearMonth => 'Jahr × Monat';

  @override
  String get unplayedRecords => 'Nie gehört';

  @override
  String get deletedEntry => 'Unbekannt';

  @override
  String variantsCount(int count) {
    return '$count Versionen';
  }

  @override
  String get statisticsEmpty => 'In diesem Zeitraum wurde noch nichts gehört.';

  @override
  String get export => 'Exportieren';

  @override
  String get exportPdf => 'PDF-Bericht';

  @override
  String get exportCsv => 'CSV (Excel)';

  @override
  String get exportSaved => 'Bericht gespeichert';

  @override
  String get loadMore => 'Mehr laden';

  @override
  String heatmapCell(String plays, String time, String listeners) {
    return 'Wiedergaben $plays · Hördauer $time · Ø $listeners Hörer';
  }

  @override
  String heatmapLivestreamCell(String listeners) {
    return 'Ø $listeners Live-Hörer';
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
      'Anonyme Zähler ohne Bezug zu einzelnen Geräten.';

  @override
  String get legendLess => 'weniger';

  @override
  String get legendMore => 'mehr';

  @override
  String get metricSkipRate => 'Abbruchquote';

  @override
  String skipRateHint(int count) {
    return 'Nur Einträge mit mindestens $count Wiedergaben.';
  }

  @override
  String skipRateValue(String rate) {
    return '$rate übersprungen';
  }

  @override
  String get trendsTitle => 'Aufsteiger und Absteiger';

  @override
  String get trendsRising => 'Aufsteiger';

  @override
  String get trendsFalling => 'Absteiger';

  @override
  String get trendsNone => 'Keine Veränderung zum Vorzeitraum.';

  @override
  String get discoveredTitle => 'Neu entdeckt';

  @override
  String get discoveredHint =>
      'Aufnahmen, die in diesem Zeitraum zum ersten Mal gehört wurden.';

  @override
  String get discoveredUnknown =>
      'Vor diesem Zeitraum gibt es noch keine Statistik.';

  @override
  String get kpiTopTenShare => 'Anteil der Top 10';

  @override
  String get kpiTopTenShareNote => 'der Wiedergaben';

  @override
  String get genreTrendTitle => 'Genre-Verlauf';

  @override
  String genreTrendHint(String bucket) {
    return 'Anteil an allen Wiedergaben pro $bucket.';
  }

  @override
  String get bucketWeek => 'Woche';

  @override
  String get bucketMonth => 'Monat';

  @override
  String get bucketYear => 'Jahr';

  @override
  String get kpiOnlineNowInfo =>
      'Geräte, die gerade mit dem Server verbunden sind, und wie viele davon gerade etwas abspielen. Nur Geräte, die ihren Online-Status teilen, es können also mehr sein.';

  @override
  String get kpiPlaysInfo =>
      'Veränderung der Wiedergaben von mindestens 10 Sekunden zum Vorzeitraum. Nur Geräte, die ihre Hörstatistik teilen, ohne Offline-Playlists.';

  @override
  String get kpiListeningTimeInfo =>
      'Veränderung der Hördauer von Aufnahmen zum Vorzeitraum. Nur Geräte, die ihre Hörstatistik teilen.';

  @override
  String get kpiAveragePlayInfo =>
      'Durchschnittliche Hördauer einer Wiedergabe auf Geräten, die ihre Hörstatistik teilen.';

  @override
  String get kpiCompletedInfo =>
      'Anteil der Wiedergaben, die bis zum Ende der Aufnahme liefen.';

  @override
  String get kpiSkippedInfo =>
      'Anteil der Wiedergaben, die zum nächsten Titel übersprungen wurden.';

  @override
  String get kpiListenersInfo =>
      'Durchschnittliche Zahl verschiedener Geräte pro Tag, die etwas gestreamt haben, Aufnahmen und Livestreams zusammen. Ein Gerät zählt pro Tag einmal. Der Server zählt sie selbst und vollständig.';

  @override
  String get kpiDistinctRecordsInfo =>
      'Anteil des Katalogs, der gehört wurde. Nur Geräte, die ihre Hörstatistik teilen, der wirkliche Anteil kann höher sein.';

  @override
  String get kpiLivestreamTimeInfo =>
      'Gesamte Zeit, in der Clients Livestreams gehört haben. Der Server misst sie jede Minute selbst.';

  @override
  String get kpiTopTenShareInfo =>
      'Anteil der Wiedergaben, der auf die zehn meistgehörten Aufnahmen entfällt. Hoch heißt: Es wird immer dasselbe gehört.';

  @override
  String get kpiDiscoveredInfo =>
      'Anteil der gehörten Aufnahmen, die in diesem Zeitraum zum ersten Mal gehört wurden, seit es Statistik gibt. Nur Geräte, die ihre Hörstatistik teilen.';

  @override
  String get livestreamServerTooOld =>
      'Livestreams brauchen Media 4.1.0 oder neuer. Bitte aktualisiere den Server, um Livestreams zu bearbeiten.';

  @override
  String get livestreamStart => 'Livestream starten';

  @override
  String get livestreamStop => 'Livestream stoppen';

  @override
  String livestreamListenersInfo(int listeners, int fallback) {
    String _temp0 = intl.Intl.pluralLogic(
      listeners,
      locale: localeName,
      other: '$listeners Hörer',
      one: '1 Hörer',
    );
    return '$_temp0, davon $fallback über HLS';
  }

  @override
  String get livestreamStateOnline => 'Live';

  @override
  String get livestreamStateStandby => 'Bereit';

  @override
  String get livestreamStateConnecting => 'Verbindet';

  @override
  String get livestreamStateSourceLost => 'Quelle verloren';

  @override
  String get livestreamStateError => 'Fehler';

  @override
  String get livestreamStateStopped => 'Gestoppt';

  @override
  String get livestreamStateOffline => 'Offline';

  @override
  String get livestreamStateWaitingForSender => 'Wartet auf Sender';

  @override
  String get livestreamWaitingForSenderHint =>
      'Der Livestream ist bereit, aber der Sender ist noch nicht verbunden. Nach einem Stopp versucht OBS es erst nach einer wachsenden Pause von bis zu einer Minute erneut. Beende den Stream in OBS und starte ihn neu, dann ist der Livestream sofort live.';

  @override
  String get livestreamSource => 'Quelle';

  @override
  String get livestreamSourceType => 'Woher kommt der Ton?';

  @override
  String get livestreamTypeHttpPull => 'Internetradio / Icecast / HLS';

  @override
  String get livestreamTypeLocalInput => 'Soundkarte / Mischpult am Server';

  @override
  String get livestreamTypeVirtualInput => 'Virtuelle Soundkarte am Server';

  @override
  String get livestreamTypeChannelServer => 'Kanal eines Kanal-Servers';

  @override
  String get livestreamTypeWebRtcPull => 'WebRTC-Quelle (WHEP)';

  @override
  String get livestreamTypeWebRtcPush => 'OBS / Browser / Encoder (WHIP)';

  @override
  String get livestreamTypeRtspSrtPull =>
      'Kamera / Encoder abrufen (RTSP, SRT)';

  @override
  String get livestreamTypeRtspSrtRtmpPush =>
      'Encoder sendet an MML (RTMP, SRT)';

  @override
  String get livestreamTypeIcecastPush =>
      'Sendeprogramm sendet an MML (Icecast, z. B. BUTT)';

  @override
  String get livestreamHelpHttpPull =>
      'Für Webradios und Streams, die schon im Internet laufen. Du brauchst die Stream-Adresse.';

  @override
  String get livestreamHelpLocalInput =>
      'Für ein Mischpult oder Mikrofon, das am Server angeschlossen ist. Wähle die Soundkarte und die Eingänge.';

  @override
  String get livestreamHelpVirtualInput =>
      'Für Programme auf dem Server, die in eine virtuelle Soundkarte spielen. Wähle die Soundkarte und die Eingänge.';

  @override
  String get livestreamHelpChannelServer =>
      'Für Kanäle eines Kanal-Servers. Du brauchst dessen Adresse und API-Key, danach wählst du den Kanal.';

  @override
  String get livestreamHelpWebRtcPull =>
      'Für Quellen, die selbst per WHEP senden. Du brauchst die WHEP-Adresse und ggf. ein Token.';

  @override
  String get livestreamHelpWebRtcPush =>
      'OBS, ein Browser oder ein Encoder sendet per WHIP an MML. Nach dem Speichern erzeugst du die Zugangsdaten unter „Senden an MML“.';

  @override
  String get livestreamHelpRtspSrtPull =>
      'Für Kameras und Encoder, die MML per RTSP oder SRT abholt. Du brauchst die Adresse und ggf. Benutzer und Passwort.';

  @override
  String get livestreamHelpRtspSrtRtmpPush =>
      'Ein Encoder sendet per RTMP oder SRT an MML. Nach dem Speichern erzeugst du die Zugangsdaten unter „Senden an MML“.';

  @override
  String get livestreamHelpIcecastPush =>
      'Ein Sendeprogramm wie BUTT oder Mixxx sendet wie an einen Icecast-Server. Nach dem Speichern erzeugst du die Zugangsdaten unter „Senden an MML“.';

  @override
  String get livestreamDelayInstant => 'Verzögerung: sofort (unter 0,2 s).';

  @override
  String get livestreamDelayOneSecond => 'Verzögerung: sofort bis 1 s.';

  @override
  String get livestreamDelayBelowOneSecond => 'Verzögerung: unter 1 s.';

  @override
  String get livestreamDelayAboutOneSecond => 'Verzögerung: ca. 1 s.';

  @override
  String get livestreamDelaySource =>
      'Verzögerung: wie die Quelle, meist 2 bis 10 s.';

  @override
  String get livestreamUrl => 'Adresse der Quelle';

  @override
  String get livestreamChannelServerUrl => 'Adresse des Kanal-Servers';

  @override
  String get livestreamUrlHint =>
      'Zugangsdaten in der Adresse werden verschlüsselt gespeichert.';

  @override
  String get livestreamHttpWarning =>
      'Die Zugangsdaten gehen unverschlüsselt über http. Nutze https, wenn die Quelle es kann.';

  @override
  String get livestreamUsername => 'Benutzer';

  @override
  String get livestreamPassword => 'Passwort';

  @override
  String get livestreamPasswordOrPassphrase => 'Passwort oder SRT-Passphrase';

  @override
  String get livestreamToken => 'Token';

  @override
  String get livestreamApiKey => 'API-Key';

  @override
  String get livestreamHeaderName => 'Header für das Token';

  @override
  String get livestreamHeaderNameHint =>
      'Leer lassen, um das Token als Bearer-Token zu senden.';

  @override
  String get livestreamQueryName => 'Query-Parameter für das Token';

  @override
  String get livestreamSecretStored =>
      'Gespeichert. Leer lassen, um es zu behalten.';

  @override
  String get livestreamRemoveSecret => 'Gespeicherte Zugangsdaten entfernen';

  @override
  String get livestreamOnDemand => 'Nur bei Bedarf verbinden';

  @override
  String get livestreamOnDemandHint =>
      'Die Quelle wird erst verbunden, wenn jemand zuhört, und 30 s nach dem letzten Hörer getrennt.';

  @override
  String get livestreamDevice => 'Soundkarte';

  @override
  String get livestreamNoDevices =>
      'Am Server ist keine Soundkarte eingebunden. Siehe die Doku zu Soundkarten im Media-Container.';

  @override
  String get livestreamNoVirtualDevices =>
      'Kein Soundserver (PulseAudio oder PipeWire) ist für Media erreichbar. Siehe die Doku zu virtuellen Soundkarten im Media-Container.';

  @override
  String get livestreamInputs => 'Eingänge';

  @override
  String livestreamInputMono(Object input) {
    return 'Eingang $input (Mono)';
  }

  @override
  String livestreamInputStereo(Object first, Object second) {
    return 'Eingänge $first+$second (Stereo)';
  }

  @override
  String get livestreamChannel => 'Kanal';

  @override
  String get livestreamChannelsLoading => 'Kanäle werden geladen …';

  @override
  String get livestreamNoChannels => 'Der Kanal-Server hat keine Kanäle.';

  @override
  String get livestreamChannelMissing =>
      'Diesen Kanal gibt es auf dem Kanal-Server nicht mehr. Bitte einen anderen wählen.';

  @override
  String get livestreamUnknownChannel =>
      'Der Kanal-Server kennt den gewählten Kanal nicht.';

  @override
  String get livestreamReasonChannelNotLive =>
      'Der Kanal sendet gerade nicht. Sobald er sendet, wird der Livestream online.';

  @override
  String get livestreamSecretReenter =>
      'Für die geänderte Adresse oder Art bitte neu eingeben.';

  @override
  String get livestreamRemoveSecretConfirm =>
      'Gespeicherte Zugangsdaten jetzt entfernen? Die Quelle wird danach ohne Zugangsdaten verbunden, bis neue gespeichert werden.';

  @override
  String get livestreamKind => 'Art';

  @override
  String get livestreamKindAudio => 'Nur Ton';

  @override
  String get livestreamKindVideo => 'Video mit Ton';

  @override
  String get livestreamAudio => 'Audio';

  @override
  String get livestreamVideo => 'Video';

  @override
  String livestreamListening(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hören zu',
      one: '1 hört zu',
    );
    return '$_temp0';
  }

  @override
  String get livestreamLiveBadge => 'LIVE';

  @override
  String get livestreamTest => 'Verbindung testen';

  @override
  String get livestreamTestOk => 'Die Quelle funktioniert.';

  @override
  String get livestreamInvalidUrl =>
      'Bitte eine gültige Adresse eingeben, z. B. https://radio.example.com/stream.';

  @override
  String get livestreamForbiddenHost =>
      'Diese Adresse ist nicht erlaubt, z. B. weil sie auf den Server selbst zeigt.';

  @override
  String get livestreamNoDevice => 'Bitte eine Soundkarte des Servers wählen.';

  @override
  String get livestreamInvalidInputs =>
      'Diese Eingänge hat die Soundkarte nicht.';

  @override
  String get livestreamNoChannel => 'Bitte einen Kanal wählen.';

  @override
  String get livestreamInvalidTokenName =>
      'Header oder Query-Parameter, nicht beides, und nur Buchstaben, Ziffern und -.';

  @override
  String get livestreamNotTestable =>
      'Diese Quelle lässt sich nicht testen, weil sie selbst an MML sendet.';

  @override
  String get livestreamSourceUnreachable => 'Quelle nicht erreichbar.';

  @override
  String get livestreamSourceUnauthorized =>
      'Die Quelle lehnt die Zugangsdaten ab.';

  @override
  String get livestreamInvalidResponse =>
      'Die Quelle sendet ein Format, das nicht unterstützt wird.';

  @override
  String livestreamReasonHostNotFound(String host) {
    return 'Der Server „$host“ wurde nicht gefunden. Prüfe die Adresse auf Tippfehler.';
  }

  @override
  String livestreamReasonConnectionRefused(String host) {
    return '„$host“ lehnt die Verbindung ab. Prüfe den Port und ob die Quelle gerade sendet.';
  }

  @override
  String livestreamReasonHostUnreachable(String host) {
    return '„$host“ ist vom Server aus nicht erreichbar. Prüfe, ob der Server ins Netz der Quelle kommt.';
  }

  @override
  String livestreamReasonTimeout(String host) {
    return '„$host“ hat nicht innerhalb von 10 Sekunden geantwortet. Eine Firewall blockiert die Verbindung oder die Quelle ist überlastet.';
  }

  @override
  String livestreamReasonTlsFailed(String host) {
    return 'Die verschlüsselte Verbindung zu „$host“ ist fehlgeschlagen, meist wegen eines ungültigen oder abgelaufenen Zertifikats.';
  }

  @override
  String livestreamReasonHttpError(int status) {
    return 'Die Quelle antwortet mit dem Fehler $status. Bei 404 stimmt der Pfad nicht, bei 5xx hat die Quelle ein Problem.';
  }

  @override
  String get livestreamReasonTooManyRedirects =>
      'Die Quelle leitet zu oft weiter. Trage die Adresse ein, unter der der Stream direkt läuft.';

  @override
  String get livestreamReasonForbiddenTarget =>
      'Die Quelle zeigt auf eine Adresse, die der Server nicht aufrufen darf, zum Beispiel ein internes Netz des Servers.';

  @override
  String livestreamReasonUnsupportedFormat(String contentType) {
    return 'Die Quelle sendet „$contentType“ statt Audio oder Video. Die Adresse zeigt vermutlich auf eine Webseite statt auf den Stream.';
  }

  @override
  String livestreamReasonNotAPlaylist(String contentType) {
    return 'Unter der Adresse liegt keine HLS-Playlist (.m3u8), sondern „$contentType“.';
  }

  @override
  String get livestreamReasonEmptyResponse =>
      'Die Quelle antwortet ohne Inhalt. Sie sendet gerade nichts.';

  @override
  String get livestreamUnknownError =>
      'Unbekannter Fehler. Bitte erneut versuchen.';

  @override
  String get livestreamMigrated =>
      'Dieser Livestream wurde übernommen. Bitte Zugangsdaten der Quelle neu eingeben und speichern.';

  @override
  String get livestreamPush => 'Senden an MML';

  @override
  String get livestreamPushSaveFirst =>
      'Speichere den Livestream, danach kannst du hier Zugangsdaten zum Senden erzeugen.';

  @override
  String get livestreamSourceSaveFirst =>
      'Die Änderungen an der Quelle sind noch nicht gespeichert. Starten und Anhören nutzen die gespeicherte Quelle, speichere also zuerst. „Verbindung testen“ prüft schon die eingegebenen Daten.';

  @override
  String get livestreamSaveKeepOpen => 'Speichern';

  @override
  String get livestreamSaveKeepOpenHint =>
      'Speichert den Livestream, ohne den Dialog zu schließen.';

  @override
  String get livestreamPushNone => 'Noch keine Zugangsdaten zum Senden.';

  @override
  String get livestreamPushExists => 'Zugangsdaten zum Senden sind vergeben.';

  @override
  String get livestreamPushCredentials => 'Zugangsdaten';

  @override
  String get livestreamPushCredentialsInfo =>
      'Das Passwort wird nur beim Erzeugen angezeigt. Neue Zugangsdaten ersetzen die bisherigen.';

  @override
  String get livestreamPushAddresses => 'Adresse im Sendeprogramm';

  @override
  String get livestreamPushCreate => 'Zugangsdaten erzeugen';

  @override
  String get livestreamPushRecreate => 'Neue Zugangsdaten erzeugen';

  @override
  String get livestreamPushRemove => 'Zugangsdaten entfernen';

  @override
  String get livestreamPushShownOnce =>
      'Das Passwort wird nur jetzt angezeigt. Kopiere es in dein Sendeprogramm.';

  @override
  String get livestreamPushUser => 'Benutzer';

  @override
  String get livestreamPushPassword => 'Passwort';

  @override
  String get livestreamPasswordPlaceholder => '<Passwort>';

  @override
  String get livestreamObs => 'OBS (WHIP)';

  @override
  String get livestreamObsHint =>
      'In OBS: Einstellungen → Stream → Dienst „WHIP“, Server = diese Adresse, Bearer-Token = Passwort. DTX im Encoder ausschalten, sonst steigt die Verzögerung nach Stille.';

  @override
  String get livestreamButt => 'BUTT / Icecast';

  @override
  String get livestreamButtHint =>
      'Servertyp Icecast, Adresse und Port aus dieser Adresse, Mount ingest/<ID>, Benutzer source, Passwort wie oben, TLS an.';

  @override
  String get livestreamRtmp => 'RTMP';

  @override
  String get livestreamSrt => 'SRT';

  @override
  String get livestreamNoIngest =>
      'Für diesen Weg ist auf dem Server nichts eingeschaltet. RTMP und SRT werden im Deployment freigeschaltet.';

  @override
  String get livestreamDiagnostics => 'Zustand';

  @override
  String livestreamRestarts(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Neustarts heute',
      one: '1 Neustart heute',
      zero: 'Keine Neustarts heute',
    );
    return '$_temp0';
  }

  @override
  String get livestreamLastError => 'Letzter Fehler';

  @override
  String get livestreamPreviewListen => 'Anhören';

  @override
  String get livestreamPreviewWatch => 'Ansehen';

  @override
  String get livestreamPreviewStop => 'Anhören beenden';

  @override
  String get livestreamPreviewOffline => 'Der Livestream sendet gerade nicht.';

  @override
  String get livestreamPreviewFailed => 'Keine Verbindung zum Livestream.';

  @override
  String get livestreamPreviewUnavailable =>
      'Anhören ist auf diesem System nicht möglich. Die Pegelanzeige zeigt, ob Ton ankommt.';

  @override
  String get statisticsLivestreams => 'Livestreams';

  @override
  String get livestreamPeak => 'Spitze';

  @override
  String get livestreamAverageListeners => 'Ø gleichzeitig';

  @override
  String get livestreamClientsPerDay => 'Ø Geräte pro Tag';

  @override
  String get livestreamTimePerClient => 'Ø Hörzeit pro Gerät und Tag';

  @override
  String get livestreamHlsShare => 'Anteil HLS';

  @override
  String get livestreamAvailability => 'Verfügbarkeit';

  @override
  String get livestreamDeleted => 'Gelöschter Livestream';

  @override
  String durationDaysDecimal(Object days) {
    return '$days Tage';
  }

  @override
  String get statisticsClients => 'Geräte';

  @override
  String get statisticsOverview => 'Übersicht';

  @override
  String get statisticsListening => 'Hören';

  @override
  String get clientsCourse => 'Geräte im Verlauf';

  @override
  String get clientsChanges => 'Registriert und gelöscht';

  @override
  String get clientsTotal => 'Registrierte Geräte';

  @override
  String get clientsTotalInfo => 'Alle Geräte, die zurzeit registriert sind.';

  @override
  String get clientsActive => 'Aktive Geräte';

  @override
  String clientsActiveInfo(int days) {
    return 'Geräte, die sich in den letzten $days Tagen beim Server gemeldet haben.';
  }

  @override
  String get clientsActivePerDay => 'Aktiv am Tag';

  @override
  String get clientsRegistered => 'Neu registriert';

  @override
  String get clientsRegisteredInfo =>
      'Geräte, die im Zeitraum registriert wurden.';

  @override
  String get clientsDeleted => 'Gelöscht';

  @override
  String get clientsDeletedInfo =>
      'Geräte, die im Zeitraum gelöscht wurden, vom Administrator oder durch Löschen der Registrierung in der App.';

  @override
  String clientsDeletedNote(int admin, int client) {
    return '$admin Administrator, $client selbst';
  }

  @override
  String get clientsDeletedByAdmin => 'Vom Administrator gelöscht';

  @override
  String get clientsDeletedByClient => 'Registrierung selbst gelöscht';

  @override
  String clientsCountedSince(String date) {
    return 'Löschungen und aktive Geräte pro Tag werden seit $date gezählt.';
  }

  @override
  String get clientsCountedSinceUnknown =>
      'Löschungen und aktive Geräte pro Tag werden ab jetzt gezählt.';

  @override
  String get aiNavigation => 'KI';

  @override
  String get aiProcessing => 'KI-Aufbereitung';

  @override
  String get aiProcessingInfo =>
      'Modelle, Titel und semantische Suche einstellen';

  @override
  String get aiEnabled => 'KI-Funktionen verwenden';

  @override
  String get aiEnabledInfo =>
      'Transkription, Aufbereitung, Vorschläge und semantische Suche. Audio und Text werden dazu an die eingestellten Endpunkte gesendet.';

  @override
  String get aiTitleGeneration => 'Titel generieren';

  @override
  String get aiTitleGenerationInfo =>
      'Für Dateien ohne Titel, mit höchstens 7 Wörtern aus dem Inhalt statt des Dateinamens.';

  @override
  String get aiTranscription => 'Transkription';

  @override
  String get aiPreparation => 'Aufbereitung';

  @override
  String get aiSemanticSearch => 'Semantische Suche';

  @override
  String get aiSharedApi => 'Gemeinsamer Endpunkt';

  @override
  String get aiSharedApiInfo =>
      'Endpunkt und API-Key gelten für alle Bereiche ohne eigenen Endpunkt. Die Modelle wählen Sie in den einzelnen Bereichen.';

  @override
  String get aiSharedApiHint =>
      'Leer lassen, um den gemeinsamen Endpunkt aus „Allgemein“ zu verwenden.';

  @override
  String get aiEndpoint => 'Endpunkt (Basis-URL)';

  @override
  String get aiEndpointHint =>
      'OpenAI-kompatibel, z. B. http://192.168.1.5:8000';

  @override
  String get aiModel => 'Modell';

  @override
  String get aiApiKey => 'API-Key';

  @override
  String get aiApiKeyStored => 'Gespeichert – leer lassen, um ihn zu behalten';

  @override
  String get aiRemoveKey => 'API-Key entfernen';

  @override
  String get aiLanguage => 'Sprache (optional, z. B. de)';

  @override
  String get aiContextTokens => 'Kontextfenster (Tokens)';

  @override
  String get aiContextTokensInfo =>
      'Größe des Kontextfensters des Modells. Lange Aufnahmen werden in Teilen aufbereitet, die hineinpassen, ohne dass Text abgeschnitten wird.';

  @override
  String get aiReasoning => 'Denkaufwand';

  @override
  String get aiReasoningDefault => 'Modellstandard';

  @override
  String get aiReasoningEffort => 'Stufe';

  @override
  String get aiReasoningToggle => 'Thinking an/aus';

  @override
  String get aiReasoningEnabled => 'Thinking aktivieren';

  @override
  String get aiReasoningInfo =>
      'Nicht jedes Modell unterstützt jede Stufe. Der Verbindungstest prüft die eingegebene Einstellung.';

  @override
  String get aiSemanticThreshold => 'Mindestähnlichkeit';

  @override
  String get aiVectorStoreMissing =>
      'Die Datenbank bietet kein pgvector. Die semantische Suche ist nicht verfügbar.';

  @override
  String get aiTest => 'Verbindung testen';

  @override
  String get aiTestInfo =>
      'Getestet werden die eingegebenen Werte, ohne sie zu speichern.';

  @override
  String get aiTestSuccess => 'Verbindung erfolgreich';

  @override
  String aiTestRateLimited(String message) {
    return 'Erreichbar, aber der Anbieter begrenzt gerade die Anfragen: $message';
  }

  @override
  String aiTestFailed(String message) {
    return 'Verbindung fehlgeschlagen: $message';
  }

  @override
  String get aiInvalidUrl =>
      'Bitte geben Sie eine http- oder https-URL eines Servers ein. localhost und die Dienste von MML sind nicht erlaubt.';

  @override
  String get aiInvalidLanguage =>
      'Bitte geben Sie einen Sprachcode aus 2–3 Kleinbuchstaben ein';

  @override
  String get aiGenres => 'Genres';

  @override
  String get aiTemplates => 'Vorlagen';

  @override
  String get aiJobs => 'Aufträge';

  @override
  String get aiWithoutGenre => 'Ohne Genre';

  @override
  String get aiTranscribe => 'Transkribieren';

  @override
  String get aiNoPrompt => 'Nur transkribieren';

  @override
  String get aiCustomPrompt => 'Eigener Prompt';

  @override
  String get aiTemplateName => 'Name';

  @override
  String get aiPrompt => 'Prompt';

  @override
  String get aiBuiltIn => 'Vorgegeben';

  @override
  String get aiAddTemplate => 'Vorlage erstellen';

  @override
  String get aiEditTemplate => 'Vorlage bearbeiten';

  @override
  String get aiEditGenre => 'Genre bearbeiten';

  @override
  String get showInstance => 'Instanz anzeigen';

  @override
  String get createRule => 'Regel erstellen';

  @override
  String get editIncomingRule => 'Eingehende Regel bearbeiten';

  @override
  String get editOutgoingRule => 'Ausgehende Regel bearbeiten';

  @override
  String get aiShowTemplate => 'Vorlage anzeigen';

  @override
  String get aiBackfill => 'Bestehende Aufnahmen verarbeiten';

  @override
  String aiBackfillDone(int count) {
    return '$count Aufnahmen werden verarbeitet';
  }

  @override
  String get aiFailedOnly => 'Nur fehlgeschlagene';

  @override
  String get aiStepTranscribe => 'Transkription';

  @override
  String get aiStepPrepare => 'Aufbereitung';

  @override
  String get aiStepTitle => 'Titel';

  @override
  String get aiStepEmbed => 'Suchindex';

  @override
  String get aiJobRunning => 'Läuft';

  @override
  String get aiJobFailed => 'Fehlgeschlagen';

  @override
  String get aiJobPending => 'Wartet';

  @override
  String get aiJobRetrying => 'Wird wiederholt';

  @override
  String get aiJobStateFilter => 'Status';

  @override
  String get aiJobStepFilter => 'Schritt';

  @override
  String get aiRetry => 'Erneut versuchen';

  @override
  String get transcript => 'Transkript';

  @override
  String get transcriptPrepared => 'Aufbereitet';

  @override
  String get transcriptRaw => 'Original';

  @override
  String get transcriptEdited => 'Von einem Admin bearbeitet';

  @override
  String get transcriptNone =>
      'Noch kein Transkript vorhanden. Sie können es selbst eingeben oder die Aufnahme verarbeiten lassen.';

  @override
  String get transcriptReprocess => 'Neu verarbeiten';

  @override
  String get transcriptReprocessQuestion =>
      'Transkript neu erstellen? Ihre Änderungen am Transkript werden ersetzt.';

  @override
  String get transcriptReprocessStarted => 'Die Aufnahme wird neu verarbeitet';

  @override
  String get aiInvalidContext =>
      'Bitte geben Sie eine Zahl zwischen 2048 und 2000000 ein';

  @override
  String get aiInvalidThreshold =>
      'Bitte geben Sie einen Wert zwischen 0,05 und 0,95 ein';

  @override
  String get aiRequired => 'Bitte geben Sie einen Text ein';

  @override
  String get aiSummarize => 'Text zusammenfassen';

  @override
  String get aiSummarizeInfo =>
      'Aus: Der ganze Text bleibt erhalten und wird nur gegliedert und korrigiert, z. B. Liedtexte und Gedichte. Es wird geprüft, dass nichts fehlt oder doppelt ist. An: Der Text wird verdichtet, z. B. eine Rede zu Zusammenfassung, rotem Faden und Zitaten; lange Aufnahmen ergeben eine gemeinsame Zusammenfassung.';

  @override
  String get aiNotTranscribed => 'Nicht transkribiert';

  @override
  String aiAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fehlversuche',
      one: '1 Fehlversuch',
    );
    return '$_temp0';
  }

  @override
  String get aiDeleteTemplatesQuestion =>
      'Die ausgewählten Vorlagen löschen? Genres mit diesen Vorlagen werden danach nur transkribiert.';

  @override
  String get transcriptExportPdf => 'Als PDF exportieren';

  @override
  String get transcriptExported => 'Transkript gespeichert';

  @override
  String get aiCancelJob => 'Auftrag abbrechen';

  @override
  String get transcribe => 'Transkribieren';

  @override
  String transcribeQuestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Die $count ausgewählten Aufnahmen transkribieren und aufbereiten? Vorhandene Transkripte werden ersetzt, außer sie wurden von einem Admin bearbeitet.',
      one:
          'Die ausgewählte Aufnahme transkribieren und aufbereiten? Ein vorhandenes Transkript wird ersetzt, außer es wurde von einem Admin bearbeitet.',
    );
    return '$_temp0';
  }

  @override
  String transcribeStarted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufnahmen werden transkribiert',
      one: '1 Aufnahme wird transkribiert',
    );
    return '$_temp0';
  }

  @override
  String get similarRecords => 'Ähnliche Aufnahmen';

  @override
  String get noSimilarRecords => 'Keine ähnlichen Aufnahmen gefunden';

  @override
  String get aiParallelProcessing => 'Transkription und Aufbereitung parallel';

  @override
  String get aiParallelProcessingInfo =>
      'Nur einschalten, wenn Transkription und Chat-Modell nicht dieselbe GPU nutzen, sonst bremsen sie sich gegenseitig.';

  @override
  String get aiStagedProcessing => 'Nach Stufen verarbeiten';

  @override
  String get aiStagedProcessingInfo =>
      'Transkribiert erst alle wartenden Aufnahmen und bereitet sie dann auf. Sinnvoll, wenn ein lokaler Server nicht alle Modelle gleichzeitig im Speicher halten kann.';

  @override
  String get excludeSelectionDescription =>
      'Umkehren: Einträge zeigen, die keinem gewählten Wert entsprechen';

  @override
  String excludedTag(String label) {
    return 'Nicht $label';
  }

  @override
  String get roles => 'Rollen';

  @override
  String get role => 'Rolle';

  @override
  String get fullAccess => 'Vollzugriff';

  @override
  String get fullAccessHint =>
      'Erlaubt alles, auch Funktionen künftiger Versionen.';

  @override
  String permissionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Berechtigungen',
      one: '1 Berechtigung',
      zero: 'Keine Berechtigungen',
    );
    return '$_temp0';
  }

  @override
  String get editRole => 'Rolle bearbeiten';

  @override
  String get createRole => 'Rolle erstellen';

  @override
  String get roleName => 'Name der Rolle';

  @override
  String get invalidRoleName => 'Bitte einen Namen angeben.';

  @override
  String get permissionAreaTranscripts => 'Transkripte';

  @override
  String get permissionAreaShareRules => 'Freigaberegeln';

  @override
  String get permissionAreaFederationPeers => 'Synchronisation – Instanzen';

  @override
  String get permissionAreaFederationInvitations =>
      'Synchronisation – Einladungen';

  @override
  String get permissionAreaFederationRules => 'Synchronisation – Regeln';

  @override
  String get permissionAreaFederationAudit => 'Synchronisation – Protokoll';

  @override
  String get permissionAreaAiJobs => 'KI – Aufträge';

  @override
  String get permissionAreaAiTemplates => 'KI – Vorlagen';

  @override
  String get permissionAreaAiGenres => 'KI – Genres';

  @override
  String get permissionAreaSettings => 'Globale Einstellungen ändern';

  @override
  String get permissionView => 'Ansehen';

  @override
  String get permissionCreate => 'Anlegen';

  @override
  String get permissionEdit => 'Bearbeiten';

  @override
  String get permissionDelete => 'Löschen';

  @override
  String get permissionUpload => 'Hochladen';

  @override
  String get permissionAssignGroups => 'Gruppen zuordnen';

  @override
  String get permissionLock => 'Sperren';

  @override
  String get permissionSync => 'Synchronisieren';

  @override
  String get permissionExport => 'Exportieren';

  @override
  String get permissionRegister => 'Registrieren';

  @override
  String get permissionStatistics => 'Statistiken ansehen';

  @override
  String get permissionControl => 'Starten und stoppen';

  @override
  String get permissionCredentials => 'Zugangsdaten verwalten';

  @override
  String get permissionApprove => 'Anfragen bestätigen oder ablehnen';

  @override
  String get permissionUnlink => 'Verbindung trennen';

  @override
  String get permissionAddress => 'Adresse ändern';

  @override
  String get permissionStart => 'Starten';

  @override
  String get permissionCancel => 'Abbrechen';

  @override
  String get permissionReprocess => 'Neu verarbeiten';

  @override
  String get permissionAssignRoles => 'Rollen zuordnen';

  @override
  String get permissionSettingsCompression => 'Komprimierung';

  @override
  String get permissionSettingsAi => 'KI';

  @override
  String get permissionSettingsStorage => 'Speicher';

  @override
  String get errorSelfDelete => 'Das eigene Konto kann nicht gelöscht werden.';

  @override
  String get errorOwnRoles =>
      'Die eigenen Rollen kann nur ein anderer Admin ändern.';

  @override
  String get errorLastSuperadmin =>
      'Es muss immer mindestens einen Superadmin geben.';

  @override
  String get errorSuperadminRequired =>
      'Nur ein Superadmin darf Vollzugriff vergeben oder Admins und Rollen mit Vollzugriff ändern.';

  @override
  String get errorRoleProtected =>
      'Die Superadmin-Rolle kann weder geändert noch gelöscht werden.';

  @override
  String get resetPassword => 'Passwort zurücksetzen';

  @override
  String get resetPasswordQuestion => 'Passwort zurücksetzen?';

  @override
  String get resetPasswordInfo =>
      'Das bisherige Passwort gilt dann nicht mehr und der Admin wird auf allen Geräten abgemeldet. Für die nächste Anmeldung wird ein Einmalpasswort erstellt.';

  @override
  String get resetPasswordAction => 'Zurücksetzen';

  @override
  String get oneTimePassword => 'Einmalpasswort';

  @override
  String get oneTimePasswordInfo =>
      'Gib das Passwort an den Admin weiter. Es wird nach dem Schließen nicht mehr angezeigt und muss bei der nächsten Anmeldung geändert werden.';

  @override
  String get errorOwnPassword =>
      'Das eigene Passwort kann nur mit dem aktuellen Passwort geändert werden.';

  @override
  String get errorMorePermissions =>
      'Der Admin hat Rechte, die dir fehlen. Sein Passwort kann nur ein Admin mit denselben Rechten zurücksetzen.';

  @override
  String get errorMissingPermissions =>
      'Die Rolle enthält Rechte, die dir fehlen. Du kannst nur Rechte vergeben, die du selbst hast.';

  @override
  String permissionRequires(String permissions) {
    return 'Benötigt: $permissions';
  }

  @override
  String rolesNotAssigned(String names) {
    return 'Die Rollen von $names wurden nicht geändert, weil du sie nicht ändern darfst.';
  }

  @override
  String get livestreamFullscreen => 'Vollbild';

  @override
  String get livestreamFullscreenExit => 'Vollbild verlassen';

  @override
  String get shareStepOptions => 'Einstellungen';

  @override
  String get shareStepLink => 'Link';

  @override
  String get livestreamPlay => 'Abspielen';

  @override
  String get livestreamPause => 'Pausieren';

  @override
  String get playOutcome => 'Ausgang der Wiedergaben';

  @override
  String get playOutcomeHint => 'Wie die Wiedergaben im Zeitraum endeten.';

  @override
  String get playCompleted => 'Bis zum Ende';

  @override
  String get playSkipped => 'Übersprungen';

  @override
  String get playAborted => 'Abgebrochen';

  @override
  String get clientsPlatforms => 'Geräte nach System';

  @override
  String get clientsPlatformsHint =>
      'Alle registrierten Geräte, unabhängig vom Zeitraum.';

  @override
  String get platformIos => 'iOS';

  @override
  String get platformAndroid => 'Android';

  @override
  String get kpiDiscoveredNote => 'der gehörten Aufnahmen';

  @override
  String get trendNew => 'neu';

  @override
  String get unplayedHint =>
      'Ohne gemeldete Wiedergabe. Geräte, die ihre Hörstatistik nicht teilen, können sie trotzdem gehört haben.';

  @override
  String statisticsShared(String share) {
    return 'Wiedergaben, Hördauer und Ranglisten stammen nur von Geräten, die ihre Hörstatistik teilen (zurzeit $share). Sie stehen deshalb als Anteile da, 100 % ist der höchste Wert. Die Hörer zählt der Server vollständig.';
  }

  @override
  String get statisticsSharedUnknown =>
      'Wiedergaben, Hördauer und Ranglisten stammen nur von Geräten, die ihre Hörstatistik teilen. Sie stehen deshalb als Anteile da, 100 % ist der höchste Wert. Die Hörer zählt der Server vollständig.';

  @override
  String get aiSuggestTitle => 'Titel von der KI ermitteln';

  @override
  String get aiSuggestingTitle => 'KI ermittelt den Titel …';

  @override
  String get aiSuggestLanguage => 'Sprache von der KI ermitteln';

  @override
  String get aiSuggestingLanguage => 'KI ermittelt die Sprache …';

  @override
  String get aiNoTitleFound => 'Die KI konnte keinen Titel ermitteln';

  @override
  String get aiNoLanguageFound => 'Die KI konnte die Sprache nicht ermitteln';

  @override
  String aiSuggestionFailed(String message) {
    return 'Die KI hat nicht geantwortet: $message';
  }

  @override
  String aiModelsFailed(String message) {
    return 'Modelle konnten nicht geladen werden: $message';
  }

  @override
  String get aiTitleMode => 'Titel aus';

  @override
  String get aiTitleModeBeginning => 'Anfang des Textes';

  @override
  String get aiTitleModeBeginningInfo =>
      'Die ersten Wörter ohne Satzzeichen, höchstens 7, z. B. für Lieder und Gedichte';

  @override
  String get aiTitleModeContent => 'Inhalt';

  @override
  String get aiTitleModeContentInfo =>
      'Das Sprachmodell benennt das Thema, z. B. für Reden';

  @override
  String get transcriptProcessing => 'Die Aufnahme wird gerade verarbeitet';

  @override
  String get transcriptChangesKept =>
      'Die Aufnahme wurde neu verarbeitet. Ihre ungespeicherten Änderungen am Transkript bleiben erhalten.';

  @override
  String get catalog => 'Katalog';

  @override
  String get covers => 'Cover';

  @override
  String get trackNumber => 'Tracknummer';

  @override
  String get invalidTrackNumber =>
      'Bitte eine Zahl von 0 bis 2147483647 eingeben.';

  @override
  String usageRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufnahmen',
      one: '1 Aufnahme',
    );
    return '$_temp0';
  }

  @override
  String usageShareRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Freigaberegeln',
      one: '1 Freigaberegel',
    );
    return '$_temp0';
  }

  @override
  String usageSyncRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Synchronisationsregeln',
      one: '1 Synchronisationsregel',
    );
    return '$_temp0';
  }

  @override
  String usageCovers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Standardcover',
      one: '1 Standardcover',
    );
    return '$_temp0';
  }

  @override
  String get usageAi => '1 KI-Einstellung';

  @override
  String get usageBitrate => '1 Bitrate';

  @override
  String get usageValidation => '1 MP3-Tag Validierung';

  @override
  String usageDefault(String values) {
    return 'Standard für $values';
  }

  @override
  String usageGenres(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Genres',
      one: '1 Genre',
    );
    return '$_temp0';
  }

  @override
  String usageArtists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Interpreten',
      one: '1 Interpret',
    );
    return '$_temp0';
  }

  @override
  String usageAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Alben',
      one: '1 Album',
    );
    return '$_temp0';
  }

  @override
  String stillUsed(String usage) {
    return 'Löschen nicht möglich, noch zugeordnet: $usage';
  }

  @override
  String get usage => 'Verwendung';

  @override
  String get usageHidden =>
      'Für diese Zuordnungen fehlt Ihnen die Berechtigung. Sie werden daher nicht einzeln angezeigt.';

  @override
  String get libraryName => 'Bezeichnung';

  @override
  String get invalidLibraryName => 'Eine Bezeichnung muss angegeben werden.';

  @override
  String get createGenre => 'Genre erstellen';

  @override
  String get createArtist => 'Interpret erstellen';

  @override
  String get createAlbum => 'Album erstellen';

  @override
  String get libraryNameExists => 'Diese Bezeichnung gibt es bereits.';

  @override
  String get editGenre => 'Genre bearbeiten';

  @override
  String get editArtist => 'Interpret bearbeiten';

  @override
  String get editAlbum => 'Album bearbeiten';

  @override
  String get editCover => 'Cover bearbeiten';

  @override
  String get createCover => 'Cover erstellen';

  @override
  String get merge => 'Zusammenführen';

  @override
  String mergeQuestion(String name) {
    return 'Mit „$name“ zusammenführen?';
  }

  @override
  String mergeMessage(String source, String target, String usage) {
    return '„$target“ gibt es bereits. Alle Zuordnungen von „$source“ werden auf „$target“ umgestellt ($usage). „$source“ wird danach gelöscht. Das kann nicht rückgängig gemacht werden.';
  }

  @override
  String mergeRulesHint(String source, String target) {
    return 'Regeln für „$source“ gelten danach für alle Aufnahmen von „$target“. Dadurch können mehr Aufnahmen geteilt oder übertragen werden.';
  }

  @override
  String get coverExists => 'Dieses Bild ist bereits in der Bibliothek.';

  @override
  String get mergeCoverQuestion => 'Cover zusammenführen?';

  @override
  String mergeCoverMessage(String usage) {
    return 'Dieses Bild gibt es bereits in der Bibliothek. Alle Zuordnungen dieses Covers werden darauf umgestellt ($usage), danach wird dieses Cover gelöscht. Andere Änderungen im Formular gehen verloren. Das kann nicht rückgängig gemacht werden.';
  }

  @override
  String get coverFromLibrary => 'Aus Bibliothek wählen';

  @override
  String get selectCover => 'Cover wählen';

  @override
  String get uploadImage => 'Bild hochladen';

  @override
  String get invalidCoverMissing => 'Bitte ein Bild wählen.';

  @override
  String get coverDefaultInfo =>
      'Wird beim Hochladen zugeordnet, wenn die Aufnahme kein Cover hat. Genre, Interpret und Album müssen passen, eine leere Auswahl passt immer.';

  @override
  String get coverWithoutName => 'Ohne Bezeichnung';

  @override
  String get coverDrop => 'Bilder hier ablegen, um sie hochzuladen';

  @override
  String coversUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Cover hochgeladen',
      one: '1 Cover hochgeladen',
    );
    return '$_temp0';
  }

  @override
  String coversSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bilder waren schon vorhanden oder ungültig',
      one: '1 Bild war schon vorhanden oder ungültig',
    );
    return '$_temp0';
  }

  @override
  String get aiImageInfo =>
      'Erstellt Cover aus einer Beschreibung. Ohne Bild-API wird die Funktion nicht angeboten.';

  @override
  String get download => 'Herunterladen';

  @override
  String coversDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Cover gespeichert',
      one: '1 Cover gespeichert',
    );
    return '$_temp0';
  }

  @override
  String get coverAi => 'Mit KI entwerfen';

  @override
  String get coverAiDescription => 'Beschreibung';

  @override
  String get coverAiInfo =>
      'Die KI erstellt das Cover nach Ihrer Beschreibung. Es wird erst mit „Übernehmen“ verwendet.';

  @override
  String get coverAiCreate => 'Entwerfen';

  @override
  String get coverAiBusy => 'Cover wird erstellt';

  @override
  String get coverAiApply => 'Übernehmen';

  @override
  String get invalidFilenameFormat =>
      'Das Format ist kein gültiger regulärer Ausdruck.';

  @override
  String selectedStillUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Löschen nicht möglich: $count gewählte Einträge sind noch zugeordnet',
      one: 'Löschen nicht möglich: 1 gewählter Eintrag ist noch zugeordnet',
    );
    return '$_temp0';
  }

  @override
  String get tagUpload => 'Rohdateien hochladen';

  @override
  String get tagUploadInfo =>
      'Aufnahmen ohne Tags aus einem Ordner nacheinander ausfüllen und hochladen.';

  @override
  String get uploadFilesInfo => 'Dateien hochladen, die schon Tags haben.';

  @override
  String get uploadFolderInfo =>
      'Alle Audiodateien eines Ordners und seiner Unterordner hochladen.';

  @override
  String uploadFormats(String formats) {
    return 'Formate: $formats';
  }

  @override
  String get uploadBack => 'Zurück zu den Uploads';

  @override
  String get uploadFileExists =>
      'Datei ist bereits in der Bibliothek vorhanden.';

  @override
  String get taggingNew => 'Neue Sitzung';

  @override
  String get taggingSource => 'Quellverzeichnis';

  @override
  String get taggingSourceMissing => 'Bitte ein Verzeichnis auswählen.';

  @override
  String get taggingChooseSource => 'Verzeichnis auswählen';

  @override
  String get taggingDate => 'Datum der Aufnahmen';

  @override
  String get taggingDateFile => 'Dateidatum';

  @override
  String get taggingDateSession => 'Datum der Sitzung';

  @override
  String get taggingStart => 'Starten';

  @override
  String get taggingOpen => 'Offen';

  @override
  String taggingProgress(int done, int total) {
    return '$done von $total bearbeitet';
  }

  @override
  String get taggingStateOpen => 'Offen';

  @override
  String get taggingStateDone => 'Bearbeitet';

  @override
  String get taggingNoSession =>
      'Wähle ein Verzeichnis mit Rohdateien, um sie zu taggen und hochzuladen.';

  @override
  String taggingFolderFailed(String folder) {
    return 'Das Verzeichnis kann nicht gelesen werden: $folder';
  }

  @override
  String get taggingFinished => 'Alle Dateien sind bearbeitet.';

  @override
  String get taggingFileChanged =>
      'Die Datei hat sich geändert oder fehlt. Ist die Aufnahme beendet, bitte erneut speichern.';

  @override
  String get taggingKeep => 'Für die Sitzung übernehmen';

  @override
  String get taggingKept => 'Gilt für die Sitzung';

  @override
  String get taggingTitleAi =>
      'Ohne Titel wird er nach dem Hochladen automatisch im Hintergrund erzeugt.';

  @override
  String get taggingTitleFile => 'Ohne Titel wird der Dateiname verwendet.';

  @override
  String get taggingCoverAuto => 'Aus der Bibliothek';

  @override
  String get taggingTrackMissing => 'Bitte eine Zahl ab 1 eingeben.';

  @override
  String get taggingReopen => 'Als offen markieren';

  @override
  String get taggingReopenHint =>
      'Datei ist bearbeitet. Zum erneuten Hochladen im Menü „Als offen markieren“ wählen.';

  @override
  String get backup => 'Backup';

  @override
  String get backupFolder => 'Backupverzeichnis';

  @override
  String get backupStateNotConfigured =>
      'Auf dem Server ist kein Backupverzeichnis eingebunden (BACKUP_PATH).';

  @override
  String get backupStateNotConnected =>
      'Verzeichnis gefunden, aber noch nicht verbunden.';

  @override
  String get backupStateConnected => 'Verbunden';

  @override
  String get backupStateUnreachable =>
      'Das Verzeichnis antwortet nicht. Aufnahmen werden nachgeholt, sobald es wieder da ist.';

  @override
  String get backupStateOtherFolder =>
      'Das Netzlaufwerk ist auf dem Server nicht eingehängt oder es ist ein anderes Laufwerk. Es wird nichts gesichert.';

  @override
  String get backupStateAccessDenied =>
      'Der Server darf im Verzeichnis nicht schreiben. Bitte die Rechte des Verzeichnisses prüfen.';

  @override
  String get backupStateDiskFull => 'Im Verzeichnis ist kein Platz mehr.';

  @override
  String get backupConnect => 'Verbinden';

  @override
  String get backupCheck => 'Prüfen';

  @override
  String get backupReplaceTitle => 'Anderes Laufwerk verbinden?';

  @override
  String get backupReplaceInfo =>
      'Fortfahren, wenn du das Laufwerk absichtlich gewechselt hast. Ist nur die NAS nicht eingehängt, würden die Aufnahmen auf dem Server statt auf der NAS landen.';

  @override
  String get backupNames => 'Ordner und Dateinamen';

  @override
  String get backupNamesInfo => 'Regel, nach der neue Dateien abgelegt werden';

  @override
  String get backupPreview => 'Vorschau';

  @override
  String get backupUseTemplate => 'Vorlage verwenden';

  @override
  String get backupTemplateDay => 'Ein Ordner je Tag';

  @override
  String get backupTemplateSessions => 'Unterordner je Sitzung';

  @override
  String get backupTemplateSession => 'Ordner je Sitzung';

  @override
  String get backupTemplateSpaces => 'Vierstelliges Jahr mit Leerzeichen';

  @override
  String get backupFolders => 'Ordner';

  @override
  String backupFolderLevel(int level) {
    return 'Ordner $level';
  }

  @override
  String get backupAddLevel => 'Ebene hinzufügen';

  @override
  String get backupRemoveLevel => 'Ebene löschen';

  @override
  String get backupFileName => 'Dateiname';

  @override
  String get backupAddPart => 'Baustein hinzufügen';

  @override
  String get backupPartMissing => 'Bitte mindestens einen Baustein hinzufügen.';

  @override
  String get backupMovePartBack => 'Nach links verschieben';

  @override
  String get backupMovePartForward => 'Nach rechts verschieben';

  @override
  String get backupSimilarNames =>
      'Aufnahmen eines Tages bekommen so leicht denselben Namen. Weitere erhalten eine Nummer, z. B. (2).';

  @override
  String get backupNamesLanguage => 'Sprache der Monate und Wochentage';

  @override
  String get backupPartText => 'Text';

  @override
  String get backupPartYear => 'Jahr';

  @override
  String get backupPartMonth => 'Monat';

  @override
  String get backupPartDay => 'Tag';

  @override
  String get backupPartWeekday => 'Wochentag';

  @override
  String get backupSession => 'Sitzung';

  @override
  String get backupSessionName => 'Name der Sitzung';

  @override
  String get backupPartFileName => 'Ursprünglicher Dateiname';

  @override
  String get backupFormat => 'Format';

  @override
  String get backupLetterCase => 'Schreibweise';

  @override
  String get backupCaseOriginal => 'Wie eingegeben';

  @override
  String get backupCaseUpper => 'Großbuchstaben';

  @override
  String get backupCaseLower => 'Kleinbuchstaben';

  @override
  String get backupSpaces => 'Leerzeichen';

  @override
  String get backupSpacesKeep => 'Beibehalten';

  @override
  String get backupSpacesRemove => 'Entfernen';

  @override
  String backupSpacesReplace(String text) {
    return 'Ersetzen durch $text';
  }

  @override
  String get backupFallback => 'Wenn leer';

  @override
  String get backupFallbackInfo => 'Ohne Eingabe entfällt der Baustein.';

  @override
  String get backupInvalidChars =>
      'In Dateinamen nicht erlaubt: / \\ : * ? \" < > |';

  @override
  String get backupTextMissing =>
      'Bitte einen Text eingeben, auch ein Leerzeichen ist möglich.';

  @override
  String get backupUpload => 'Im Backup sichern';

  @override
  String get backupUploadInfo =>
      'Als MP3 mit Tags. Die Quelldatei bleibt unverändert.';

  @override
  String get backupStateSaved => 'Gesichert';

  @override
  String get backupStateWaiting => 'Wartet';

  @override
  String get backupStateProblem => 'Problem';

  @override
  String get backupStateNone => 'Nicht gesichert';

  @override
  String backupSavedAt(String date) {
    return 'Gesichert am $date';
  }

  @override
  String get backupWaitingInfo => 'Wird in Kürze gesichert.';

  @override
  String backupRetryAt(String reason, String date) {
    return '$reason Nächster Versuch: $date';
  }

  @override
  String get backupFileChanged =>
      'Die Datei wurde außerhalb von MML geändert und wird nicht mehr aktualisiert.';

  @override
  String get backupFileMissing =>
      'Die Datei wurde im Backup gelöscht oder verschoben.';

  @override
  String get backupErrorSource => 'Die Audiodatei fehlt in der Bibliothek.';

  @override
  String get backupErrorUnreachable =>
      'Das Backupverzeichnis ist nicht erreichbar.';

  @override
  String get backupErrorFailed => 'Die Datei konnte nicht geschrieben werden.';

  @override
  String get backupErrorConflict => 'Dieser Dateiname wird schon verwendet.';

  @override
  String get backupErrorNotFound => 'Die Datei gibt es nicht mehr.';

  @override
  String get backupErrorPath =>
      'Bitte einen gültigen Pfad mit der Endung .mp3 eingeben, Ordner mit / trennen.';

  @override
  String backupRulePath(String path) {
    return 'Nach der aktuellen Regel: $path';
  }

  @override
  String get backupRename => 'Umbenennen';

  @override
  String get backupCreate => 'Neu anlegen';

  @override
  String get backupPath => 'Pfad im Backup';

  @override
  String get backupRetry => 'Erneut versuchen';

  @override
  String get backupOverwrite => 'Tags überschreiben';

  @override
  String get backupLink => 'Vorhandene Datei verknüpfen';

  @override
  String get backupUnlinkInfo =>
      'Die Datei bleibt im Backup, wird aber nicht mehr aktualisiert.';

  @override
  String get backupChooseFile => 'Datei im Backup auswählen';

  @override
  String get backupChooseFileInfo =>
      'Gezeigt wird das Backupverzeichnis des Servers.';

  @override
  String get backupFileLinked => 'Bereits verknüpft';

  @override
  String get backupFolderUp => 'Übergeordneter Ordner';

  @override
  String get backupFolderEmpty => 'Keine Ordner oder MP3-Dateien.';

  @override
  String backupSelected(int count) {
    return '$count Aufnahmen werden gesichert.';
  }

  @override
  String get backupDeleteInfo =>
      'Dateien im Backup bleiben erhalten. Noch nicht gesicherte Aufnahmen werden nicht mehr gesichert.';

  @override
  String backupProblems(int count) {
    return 'Backup: $count Aufnahmen brauchen Aufmerksamkeit. Der Filter „Backup“ zeigt sie.';
  }

  @override
  String backupDelayed(int count) {
    return 'Das Backupverzeichnis ist seit über einem Tag nicht erreichbar. $count Aufnahmen warten.';
  }

  @override
  String backupWaitingCount(int count) {
    return '$count warten auf Backup';
  }

  @override
  String get backupAddHyphen => 'Bindestrich -';

  @override
  String get backupAddUnderscore => 'Unterstrich _';

  @override
  String get backupAddSpace => 'Leerzeichen';

  @override
  String get backupAddText => 'Eigener Text';

  @override
  String get backupRecordInfo =>
      'Als MP3 mit Tags, die bei Änderungen aktualisiert werden.';

  @override
  String get backupReplacesTags =>
      'Beim Speichern ersetzt MML die Tags dieser Datei. Audio, Name und Ort bleiben gleich.';

  @override
  String get backupResetPath => 'Pfad zurücksetzen';

  @override
  String get backupUse => 'Backup verwenden';

  @override
  String get backupUseInfo => 'Aufnahmen auf NAS oder Netzwerkordner sichern';

  @override
  String get backupUseOffInfo =>
      'Es wird nichts gesichert. Vorhandene Dateien bleiben erhalten.';
}
