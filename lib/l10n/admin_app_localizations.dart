import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'admin_app_localizations_de.dart';
import 'admin_app_localizations_en.dart';
import 'admin_app_localizations_ru.dart';
import 'admin_app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/admin_app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('ru'),
    Locale('uk'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In de, this message translates to:
  /// **'Meine Mediathek Administration'**
  String get appTitle;

  /// No description provided for @serverName.
  ///
  /// In de, this message translates to:
  /// **'Server (Domain:Port)'**
  String get serverName;

  /// No description provided for @serverNameUnchanged.
  ///
  /// In de, this message translates to:
  /// **'Server (Domain:Port) (unverändert)'**
  String get serverNameUnchanged;

  /// No description provided for @invalidServerName.
  ///
  /// In de, this message translates to:
  /// **'Eine korrekte Serveradresse muss angegeben werden!'**
  String get invalidServerName;

  /// No description provided for @login.
  ///
  /// In de, this message translates to:
  /// **'Anmelden'**
  String get login;

  /// No description provided for @username.
  ///
  /// In de, this message translates to:
  /// **'Benutzername'**
  String get username;

  /// No description provided for @password.
  ///
  /// In de, this message translates to:
  /// **'Passwort'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In de, this message translates to:
  /// **'Passwort anzeigen'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In de, this message translates to:
  /// **'Passwort verbergen'**
  String get hidePassword;

  /// No description provided for @passwordUnchanged.
  ///
  /// In de, this message translates to:
  /// **'Passwort (unverändert)'**
  String get passwordUnchanged;

  /// No description provided for @clientId.
  ///
  /// In de, this message translates to:
  /// **'Client-ID'**
  String get clientId;

  /// No description provided for @clientIdUnchanged.
  ///
  /// In de, this message translates to:
  /// **'Client-ID (unverändert)'**
  String get clientIdUnchanged;

  /// No description provided for @appKey.
  ///
  /// In de, this message translates to:
  /// **'App-Schlüssel'**
  String get appKey;

  /// No description provided for @appKeyUnchanged.
  ///
  /// In de, this message translates to:
  /// **'App-Schlüssel (unverändert)'**
  String get appKeyUnchanged;

  /// No description provided for @invalidClientId.
  ///
  /// In de, this message translates to:
  /// **'Eine korrekte Client-ID muss angegeben werden!'**
  String get invalidClientId;

  /// No description provided for @invalidAppKey.
  ///
  /// In de, this message translates to:
  /// **'Ein korrekter App-Schlüssel muss angegeben werden!'**
  String get invalidAppKey;

  /// No description provided for @invalidUsername.
  ///
  /// In de, this message translates to:
  /// **'Bitte geben Sie Ihren Benutzernamen an!'**
  String get invalidUsername;

  /// No description provided for @invalidPassword.
  ///
  /// In de, this message translates to:
  /// **'Bitte geben Sie Ihr Passwort an!'**
  String get invalidPassword;

  /// No description provided for @badCertificate.
  ///
  /// In de, this message translates to:
  /// **'Es ist ein Zertifikatsfehler aufgetreten!'**
  String get badCertificate;

  /// No description provided for @unexpectedError.
  ///
  /// In de, this message translates to:
  /// **'Es ist ein unerwarteter Fehler aufgetreten: {message}'**
  String unexpectedError(String message);

  /// No description provided for @forbidden.
  ///
  /// In de, this message translates to:
  /// **'Sie haben nicht die notwendigen Rechte, die Aktion auszuführen!'**
  String get forbidden;

  /// No description provided for @incorrectCredentials.
  ///
  /// In de, this message translates to:
  /// **'Anmeldung fehlgeschlagen!'**
  String get incorrectCredentials;

  /// No description provided for @tooManyLogins.
  ///
  /// In de, this message translates to:
  /// **'Zu viele Anmeldeversuche. Warte kurz und versuche es dann erneut.'**
  String get tooManyLogins;

  /// No description provided for @approveClient.
  ///
  /// In de, this message translates to:
  /// **'Freigeben'**
  String get approveClient;

  /// No description provided for @approveClientTitle.
  ///
  /// In de, this message translates to:
  /// **'Gerät freigeben'**
  String get approveClientTitle;

  /// No description provided for @rejectClient.
  ///
  /// In de, this message translates to:
  /// **'Ablehnen'**
  String get rejectClient;

  /// No description provided for @clientRejected.
  ///
  /// In de, this message translates to:
  /// **'Das Gerät wurde abgelehnt oder existiert nicht mehr.'**
  String get clientRejected;

  /// No description provided for @clientPending.
  ///
  /// In de, this message translates to:
  /// **'Wartet auf Freigabe'**
  String get clientPending;

  /// No description provided for @decideLater.
  ///
  /// In de, this message translates to:
  /// **'Später entscheiden'**
  String get decideLater;

  /// No description provided for @pendingClientQuestion.
  ///
  /// In de, this message translates to:
  /// **'Gerät noch nicht freigegeben'**
  String get pendingClientQuestion;

  /// No description provided for @pendingClientInfo.
  ///
  /// In de, this message translates to:
  /// **'Das Gerät bekommt keine Daten, bis du es freigibst. Du findest es in der Liste der Geräte. Beim Ablehnen wird es gelöscht.'**
  String get pendingClientInfo;

  /// No description provided for @confirmationCode.
  ///
  /// In de, this message translates to:
  /// **'Bestätigungscode'**
  String get confirmationCode;

  /// No description provided for @codeMatches.
  ///
  /// In de, this message translates to:
  /// **'Stimmt überein'**
  String get codeMatches;

  /// No description provided for @codeDiffers.
  ///
  /// In de, this message translates to:
  /// **'Stimmt nicht'**
  String get codeDiffers;

  /// No description provided for @personChecked.
  ///
  /// In de, this message translates to:
  /// **'Person geprüft'**
  String get personChecked;

  /// No description provided for @codeNotSupported.
  ///
  /// In de, this message translates to:
  /// **'Die App des Geräts ist zu alt und zeigt keinen Code. Prüfe, ob du die Person kennst und sie das Gerät gerade registriert.'**
  String get codeNotSupported;

  /// No description provided for @enterCodeHint.
  ///
  /// In de, this message translates to:
  /// **'Gib die 4 Ziffern ein, die das Gerät anzeigt.'**
  String get enterCodeHint;

  /// No description provided for @compareCodeHint.
  ///
  /// In de, this message translates to:
  /// **'Zeigt das Gerät dieselben Ziffern?'**
  String get compareCodeHint;

  /// No description provided for @wrongCode.
  ///
  /// In de, this message translates to:
  /// **'Der Code stimmt nicht. Nach 5 falschen Codes wird das Gerät gelöscht.'**
  String get wrongCode;

  /// No description provided for @settingsDevicesInfo.
  ///
  /// In de, this message translates to:
  /// **'Registrierung neuer Geräte'**
  String get settingsDevicesInfo;

  /// No description provided for @confirmationOff.
  ///
  /// In de, this message translates to:
  /// **'Aus'**
  String get confirmationOff;

  /// No description provided for @confirmationCompare.
  ///
  /// In de, this message translates to:
  /// **'Vergleichen'**
  String get confirmationCompare;

  /// No description provided for @confirmationEnter.
  ///
  /// In de, this message translates to:
  /// **'Eintippen'**
  String get confirmationEnter;

  /// No description provided for @confirmationOffInfo.
  ///
  /// In de, this message translates to:
  /// **'Neue Geräte werden ohne Code freigegeben.'**
  String get confirmationOffInfo;

  /// No description provided for @confirmationCompareInfo.
  ///
  /// In de, this message translates to:
  /// **'Gerät und Admin-App zeigen dieselben 4 Ziffern, der Admin vergleicht sie.'**
  String get confirmationCompareInfo;

  /// No description provided for @confirmationEnterInfo.
  ///
  /// In de, this message translates to:
  /// **'Nur das Gerät zeigt 4 Ziffern, der Admin tippt sie ein.'**
  String get confirmationEnterInfo;

  /// No description provided for @confirmationOldApps.
  ///
  /// In de, this message translates to:
  /// **'Aktualisiere zuerst alle Admin- und Registrierungs-Apps dieses Servers. Versionen vor 4.1.0 können mit dieser Einstellung keine Geräte freigeben.'**
  String get confirmationOldApps;

  /// No description provided for @records.
  ///
  /// In de, this message translates to:
  /// **'Aufnahmen'**
  String get records;

  /// No description provided for @adminUsers.
  ///
  /// In de, this message translates to:
  /// **'Admins'**
  String get adminUsers;

  /// No description provided for @devices.
  ///
  /// In de, this message translates to:
  /// **'Geräte'**
  String get devices;

  /// No description provided for @settings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get settings;

  /// No description provided for @logout.
  ///
  /// In de, this message translates to:
  /// **'Abmelden'**
  String get logout;

  /// No description provided for @navLibrary.
  ///
  /// In de, this message translates to:
  /// **'Bibliothek'**
  String get navLibrary;

  /// No description provided for @navListeners.
  ///
  /// In de, this message translates to:
  /// **'Hörer'**
  String get navListeners;

  /// No description provided for @navAdministration.
  ///
  /// In de, this message translates to:
  /// **'Verwaltung'**
  String get navAdministration;

  /// No description provided for @navOperations.
  ///
  /// In de, this message translates to:
  /// **'Betrieb'**
  String get navOperations;

  /// No description provided for @profile.
  ///
  /// In de, this message translates to:
  /// **'Profil'**
  String get profile;

  /// No description provided for @relogin.
  ///
  /// In de, this message translates to:
  /// **'Sie wurden automatisch abgemeldet! Bitte melden Sie sich neu an!'**
  String get relogin;

  /// No description provided for @advanced.
  ///
  /// In de, this message translates to:
  /// **'Erweitert'**
  String get advanced;

  /// No description provided for @add.
  ///
  /// In de, this message translates to:
  /// **'Hinzufügen'**
  String get add;

  /// No description provided for @remove.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get remove;

  /// No description provided for @open.
  ///
  /// In de, this message translates to:
  /// **'Öffnen'**
  String get open;

  /// No description provided for @select.
  ///
  /// In de, this message translates to:
  /// **'Auswählen'**
  String get select;

  /// No description provided for @cancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancel;

  /// No description provided for @filter.
  ///
  /// In de, this message translates to:
  /// **'Filter'**
  String get filter;

  /// Tooltip of the button in a group header, which filters the list by the group
  ///
  /// In de, this message translates to:
  /// **'Nach dieser Gruppe filtern'**
  String get filterByGroup;

  /// No description provided for @removeAllFilters.
  ///
  /// In de, this message translates to:
  /// **'Alle Filter entfernen'**
  String get removeAllFilters;

  /// No description provided for @play.
  ///
  /// In de, this message translates to:
  /// **'Abspielen'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In de, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @playbackPosition.
  ///
  /// In de, this message translates to:
  /// **'Wiedergabeposition'**
  String get playbackPosition;

  /// No description provided for @settingsAccount.
  ///
  /// In de, this message translates to:
  /// **'Konto'**
  String get settingsAccount;

  /// No description provided for @settingsAccountInfo.
  ///
  /// In de, this message translates to:
  /// **'Benutzer, Passwort und Sitzungen'**
  String get settingsAccountInfo;

  /// No description provided for @settingsAppearance.
  ///
  /// In de, this message translates to:
  /// **'Darstellung & Sprache'**
  String get settingsAppearance;

  /// No description provided for @settingsAppearanceInfo.
  ///
  /// In de, this message translates to:
  /// **'Hell oder dunkel, Farben und Sprache'**
  String get settingsAppearanceInfo;

  /// No description provided for @settingsRecordsInfo.
  ///
  /// In de, this message translates to:
  /// **'Darstellung der Aufnahmenliste'**
  String get settingsRecordsInfo;

  /// No description provided for @groupingInfo.
  ///
  /// In de, this message translates to:
  /// **'Wonach die Aufnahmen in der Liste gruppiert werden'**
  String get groupingInfo;

  /// Toggle: date and album group headers show the album above the date
  ///
  /// In de, this message translates to:
  /// **'Album vor dem Datum zeigen'**
  String get groupAlbumFirst;

  /// No description provided for @settingsUploadInfo.
  ///
  /// In de, this message translates to:
  /// **'Bitraten, Validierung und Backup'**
  String get settingsUploadInfo;

  /// No description provided for @settingsShareInfo.
  ///
  /// In de, this message translates to:
  /// **'Standardwerte und eigene Links'**
  String get settingsShareInfo;

  /// No description provided for @settingsSyncInfo.
  ///
  /// In de, this message translates to:
  /// **'Aufbewahrung des Audit-Logs'**
  String get settingsSyncInfo;

  /// No description provided for @settingsAiInfo.
  ///
  /// In de, this message translates to:
  /// **'Verarbeitung durch die KI'**
  String get settingsAiInfo;

  /// No description provided for @settingsStatisticsInfo.
  ///
  /// In de, this message translates to:
  /// **'Erfassung und Aufbewahrung'**
  String get settingsStatisticsInfo;

  /// No description provided for @settingsStorageInfo.
  ///
  /// In de, this message translates to:
  /// **'Belegung und Warnschwelle'**
  String get settingsStorageInfo;

  /// No description provided for @settingsCacheInfo.
  ///
  /// In de, this message translates to:
  /// **'Zwischengespeicherte Bilder'**
  String get settingsCacheInfo;

  /// No description provided for @connectionSettingsInfo.
  ///
  /// In de, this message translates to:
  /// **'Adresse und QR-Code zum Verbinden der App'**
  String get connectionSettingsInfo;

  /// No description provided for @sessionsInfo.
  ///
  /// In de, this message translates to:
  /// **'Geräte, auf denen du angemeldet bist'**
  String get sessionsInfo;

  /// No description provided for @defaultBitrateInfo.
  ///
  /// In de, this message translates to:
  /// **'Bitrate, mit der neue Aufnahmen komprimiert werden'**
  String get defaultBitrateInfo;

  /// No description provided for @genreBitratesInfo.
  ///
  /// In de, this message translates to:
  /// **'Eigene Bitrate für einzelne Genres'**
  String get genreBitratesInfo;

  /// No description provided for @uploadValidationInfo.
  ///
  /// In de, this message translates to:
  /// **'Welche MP3-Tags beim Hochladen gesetzt sein müssen'**
  String get uploadValidationInfo;

  /// No description provided for @shareSettingsInfo.
  ///
  /// In de, this message translates to:
  /// **'Gültigkeit und Grenzen geteilter Links'**
  String get shareSettingsInfo;

  /// No description provided for @shareMyLinksInfo.
  ///
  /// In de, this message translates to:
  /// **'Von dir erstellte Links ansehen und löschen'**
  String get shareMyLinksInfo;

  /// No description provided for @themeModeInfo.
  ///
  /// In de, this message translates to:
  /// **'Hell, dunkel oder wie das System'**
  String get themeModeInfo;

  /// No description provided for @colorsInfo.
  ///
  /// In de, this message translates to:
  /// **'Farbschema der App'**
  String get colorsInfo;

  /// No description provided for @languageInfo.
  ///
  /// In de, this message translates to:
  /// **'Sprache der Oberfläche'**
  String get languageInfo;

  /// No description provided for @statisticsYearsInfo.
  ///
  /// In de, this message translates to:
  /// **'Wie viele Jahre zusammengefasst bleiben'**
  String get statisticsYearsInfo;

  /// No description provided for @cacheRemoveTimeInfo.
  ///
  /// In de, this message translates to:
  /// **'Wie lange Bilder zwischengespeichert bleiben'**
  String get cacheRemoveTimeInfo;

  /// No description provided for @licensesInfo.
  ///
  /// In de, this message translates to:
  /// **'Lizenzen der verwendeten Pakete'**
  String get licensesInfo;

  /// No description provided for @versionInfo.
  ///
  /// In de, this message translates to:
  /// **'Version der Admin-App'**
  String get versionInfo;

  /// No description provided for @noSettingsFound.
  ///
  /// In de, this message translates to:
  /// **'Keine passende Einstellung'**
  String get noSettingsFound;

  /// No description provided for @shortcuts.
  ///
  /// In de, this message translates to:
  /// **'Tastenkürzel'**
  String get shortcuts;

  /// No description provided for @shortcutsInfo.
  ///
  /// In de, this message translates to:
  /// **'Bedienung per Tastatur'**
  String get shortcutsInfo;

  /// No description provided for @shortcutSearch.
  ///
  /// In de, this message translates to:
  /// **'Suche fokussieren'**
  String get shortcutSearch;

  /// No description provided for @shortcutSettings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen öffnen'**
  String get shortcutSettings;

  /// No description provided for @shortcutSave.
  ///
  /// In de, this message translates to:
  /// **'Formular speichern'**
  String get shortcutSave;

  /// No description provided for @shortcutClose.
  ///
  /// In de, this message translates to:
  /// **'Formular schließen'**
  String get shortcutClose;

  /// No description provided for @shortcutReload.
  ///
  /// In de, this message translates to:
  /// **'Liste neu laden'**
  String get shortcutReload;

  /// No description provided for @keyControl.
  ///
  /// In de, this message translates to:
  /// **'Strg'**
  String get keyControl;

  /// No description provided for @keyDelete.
  ///
  /// In de, this message translates to:
  /// **'Entf'**
  String get keyDelete;

  /// No description provided for @addGroup.
  ///
  /// In de, this message translates to:
  /// **'Gruppe'**
  String get addGroup;

  /// No description provided for @cover.
  ///
  /// In de, this message translates to:
  /// **'Cover'**
  String get cover;

  /// No description provided for @enlargeCover.
  ///
  /// In de, this message translates to:
  /// **'Cover vergrößern'**
  String get enlargeCover;

  /// No description provided for @enlargeQrCode.
  ///
  /// In de, this message translates to:
  /// **'QR-Code vergrößern'**
  String get enlargeQrCode;

  /// No description provided for @stepOf.
  ///
  /// In de, this message translates to:
  /// **'Schritt {step} von {count}'**
  String stepOf(int step, int count);

  /// No description provided for @uploadRunning.
  ///
  /// In de, this message translates to:
  /// **'{count} laufen · {percent} %'**
  String uploadRunning(int count, int percent);

  /// No description provided for @uploadDone.
  ///
  /// In de, this message translates to:
  /// **'Uploads fertig'**
  String get uploadDone;

  /// No description provided for @registerStepScan.
  ///
  /// In de, this message translates to:
  /// **'Scannen'**
  String get registerStepScan;

  /// No description provided for @registerStepConfirm.
  ///
  /// In de, this message translates to:
  /// **'Validierung'**
  String get registerStepConfirm;

  /// No description provided for @registerStepCheck.
  ///
  /// In de, this message translates to:
  /// **'Ähnliche prüfen'**
  String get registerStepCheck;

  /// No description provided for @registerStepData.
  ///
  /// In de, this message translates to:
  /// **'Gerät benennen'**
  String get registerStepData;

  /// No description provided for @registerStepDone.
  ///
  /// In de, this message translates to:
  /// **'Registriert'**
  String get registerStepDone;

  /// No description provided for @deleteQuestion.
  ///
  /// In de, this message translates to:
  /// **'Endgültig löschen?'**
  String get deleteQuestion;

  /// No description provided for @saveNow.
  ///
  /// In de, this message translates to:
  /// **'Jetzt speichern'**
  String get saveNow;

  /// No description provided for @stepBack.
  ///
  /// In de, this message translates to:
  /// **'Zurück'**
  String get stepBack;

  /// No description provided for @uploadNavigation.
  ///
  /// In de, this message translates to:
  /// **'Upload'**
  String get uploadNavigation;

  /// No description provided for @uploads.
  ///
  /// In de, this message translates to:
  /// **'Uploads'**
  String get uploads;

  /// No description provided for @uploadStart.
  ///
  /// In de, this message translates to:
  /// **'Hochladen'**
  String get uploadStart;

  /// No description provided for @uploadDrop.
  ///
  /// In de, this message translates to:
  /// **'Audiodateien oder Ordner hier ablegen'**
  String get uploadDrop;

  /// No description provided for @uploadUnsupported.
  ///
  /// In de, this message translates to:
  /// **'Format wird nicht unterstützt, übersprungen: {files}'**
  String uploadUnsupported(Object files);

  /// No description provided for @uploadQueueEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Uploads.'**
  String get uploadQueueEmpty;

  /// No description provided for @uploadCancel.
  ///
  /// In de, this message translates to:
  /// **'Upload abbrechen'**
  String get uploadCancel;

  /// No description provided for @uploadClear.
  ///
  /// In de, this message translates to:
  /// **'Erledigte entfernen'**
  String get uploadClear;

  /// No description provided for @uploadOpen.
  ///
  /// In de, this message translates to:
  /// **'Upload-Seite öffnen'**
  String get uploadOpen;

  /// No description provided for @uploadProgress.
  ///
  /// In de, this message translates to:
  /// **'{done} von {total} erledigt'**
  String uploadProgress(int done, int total);

  /// No description provided for @uploadFileTooLarge.
  ///
  /// In de, this message translates to:
  /// **'Datei ist zu groß.'**
  String get uploadFileTooLarge;

  /// No description provided for @uploadStateWaiting.
  ///
  /// In de, this message translates to:
  /// **'Wartet'**
  String get uploadStateWaiting;

  /// No description provided for @uploadStateUploading.
  ///
  /// In de, this message translates to:
  /// **'Wird hochgeladen'**
  String get uploadStateUploading;

  /// No description provided for @uploadStateDone.
  ///
  /// In de, this message translates to:
  /// **'Hochgeladen'**
  String get uploadStateDone;

  /// No description provided for @uploadStateInvalid.
  ///
  /// In de, this message translates to:
  /// **'Ungültig'**
  String get uploadStateInvalid;

  /// No description provided for @uploadStateFailed.
  ///
  /// In de, this message translates to:
  /// **'Fehlgeschlagen'**
  String get uploadStateFailed;

  /// No description provided for @uploadStateCancelled.
  ///
  /// In de, this message translates to:
  /// **'Abgebrochen'**
  String get uploadStateCancelled;

  /// No description provided for @updateAvailable.
  ///
  /// In de, this message translates to:
  /// **'Update {version} verfügbar'**
  String updateAvailable(String version);

  /// No description provided for @selectedCount.
  ///
  /// In de, this message translates to:
  /// **'{count} ausgewählt'**
  String selectedCount(int count);

  /// No description provided for @saved.
  ///
  /// In de, this message translates to:
  /// **'Gespeichert'**
  String get saved;

  /// No description provided for @discardChanges.
  ///
  /// In de, this message translates to:
  /// **'Änderungen verwerfen?'**
  String get discardChanges;

  /// No description provided for @discardChangesInfo.
  ///
  /// In de, this message translates to:
  /// **'Die Änderungen in diesem Formular wurden noch nicht gespeichert.'**
  String get discardChangesInfo;

  /// No description provided for @discard.
  ///
  /// In de, this message translates to:
  /// **'Verwerfen'**
  String get discard;

  /// No description provided for @apply.
  ///
  /// In de, this message translates to:
  /// **'Anwenden'**
  String get apply;

  /// No description provided for @requiredHint.
  ///
  /// In de, this message translates to:
  /// **'* Pflichtfeld'**
  String get requiredHint;

  /// No description provided for @grouping.
  ///
  /// In de, this message translates to:
  /// **'Gruppieren'**
  String get grouping;

  /// No description provided for @groupingDateAlbum.
  ///
  /// In de, this message translates to:
  /// **'Datum + Album'**
  String get groupingDateAlbum;

  /// No description provided for @groupingDate.
  ///
  /// In de, this message translates to:
  /// **'Datum'**
  String get groupingDate;

  /// No description provided for @groupingNone.
  ///
  /// In de, this message translates to:
  /// **'Keine'**
  String get groupingNone;

  /// No description provided for @groupingAlbum.
  ///
  /// In de, this message translates to:
  /// **'Album'**
  String get groupingAlbum;

  /// No description provided for @groupingArtist.
  ///
  /// In de, this message translates to:
  /// **'Interpret'**
  String get groupingArtist;

  /// No description provided for @groupingGenre.
  ///
  /// In de, this message translates to:
  /// **'Genre'**
  String get groupingGenre;

  /// No description provided for @groupingMonth.
  ///
  /// In de, this message translates to:
  /// **'Monat'**
  String get groupingMonth;

  /// No description provided for @groupingYear.
  ///
  /// In de, this message translates to:
  /// **'Jahr'**
  String get groupingYear;

  /// No description provided for @groupingLanguage.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get groupingLanguage;

  /// No description provided for @withoutAlbum.
  ///
  /// In de, this message translates to:
  /// **'Ohne Album'**
  String get withoutAlbum;

  /// No description provided for @withoutArtist.
  ///
  /// In de, this message translates to:
  /// **'Ohne Interpret'**
  String get withoutArtist;

  /// No description provided for @withoutGenre.
  ///
  /// In de, this message translates to:
  /// **'Ohne Genre'**
  String get withoutGenre;

  /// No description provided for @withoutLanguage.
  ///
  /// In de, this message translates to:
  /// **'Ohne Sprache'**
  String get withoutLanguage;

  /// No description provided for @shortcutNew.
  ///
  /// In de, this message translates to:
  /// **'Neu anlegen'**
  String get shortcutNew;

  /// No description provided for @shortcutDelete.
  ///
  /// In de, this message translates to:
  /// **'Löschen (mit Rückfrage)'**
  String get shortcutDelete;

  /// No description provided for @shortcutMove.
  ///
  /// In de, this message translates to:
  /// **'Zeile wählen'**
  String get shortcutMove;

  /// No description provided for @shortcutOpen.
  ///
  /// In de, this message translates to:
  /// **'Zeile öffnen'**
  String get shortcutOpen;

  /// No description provided for @shortcutArea.
  ///
  /// In de, this message translates to:
  /// **'Bereich öffnen'**
  String get shortcutArea;

  /// No description provided for @shortcutsGeneral.
  ///
  /// In de, this message translates to:
  /// **'Allgemein'**
  String get shortcutsGeneral;

  /// No description provided for @shortcutsList.
  ///
  /// In de, this message translates to:
  /// **'Listen'**
  String get shortcutsList;

  /// No description provided for @shortcutsForm.
  ///
  /// In de, this message translates to:
  /// **'Formular'**
  String get shortcutsForm;

  /// No description provided for @moreActions.
  ///
  /// In de, this message translates to:
  /// **'Weitere Aktionen'**
  String get moreActions;

  /// No description provided for @settingsInfo.
  ///
  /// In de, this message translates to:
  /// **'Version und Lizenzen'**
  String get settingsInfo;

  /// No description provided for @general.
  ///
  /// In de, this message translates to:
  /// **'Allgemein'**
  String get general;

  /// No description provided for @next.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get next;

  /// No description provided for @edit.
  ///
  /// In de, this message translates to:
  /// **'Bearbeiten'**
  String get edit;

  /// No description provided for @secretStored.
  ///
  /// In de, this message translates to:
  /// **'Gespeichert'**
  String get secretStored;

  /// No description provided for @transcriptSave.
  ///
  /// In de, this message translates to:
  /// **'Transkript speichern'**
  String get transcriptSave;

  /// No description provided for @transcriptSaved.
  ///
  /// In de, this message translates to:
  /// **'Transkript gespeichert'**
  String get transcriptSaved;

  /// No description provided for @transcriptTimed.
  ///
  /// In de, this message translates to:
  /// **'Mit Zeiten'**
  String get transcriptTimed;

  /// No description provided for @transcriptSeek.
  ///
  /// In de, this message translates to:
  /// **'Ab hier abspielen'**
  String get transcriptSeek;

  /// No description provided for @search.
  ///
  /// In de, this message translates to:
  /// **'Suchen'**
  String get search;

  /// No description provided for @clearSearch.
  ///
  /// In de, this message translates to:
  /// **'Suche löschen'**
  String get clearSearch;

  /// No description provided for @save.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get save;

  /// No description provided for @noChanges.
  ///
  /// In de, this message translates to:
  /// **'Keine Änderungen'**
  String get noChanges;

  /// No description provided for @confirmAccount.
  ///
  /// In de, this message translates to:
  /// **'Bitte aktualisieren Sie Ihr Passwort, um fortzufahren.'**
  String get confirmAccount;

  /// No description provided for @actualPassword.
  ///
  /// In de, this message translates to:
  /// **'Aktuelles Passwort'**
  String get actualPassword;

  /// No description provided for @newPassword.
  ///
  /// In de, this message translates to:
  /// **'Neues Passwort'**
  String get newPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In de, this message translates to:
  /// **'Passwort bestätigen'**
  String get confirmNewPassword;

  /// No description provided for @invalidConfirmPasswords.
  ///
  /// In de, this message translates to:
  /// **'Neues Passwort stimmt mit Überprüfung nicht überein.'**
  String get invalidConfirmPasswords;

  /// No description provided for @updatePasswordFailed.
  ///
  /// In de, this message translates to:
  /// **'Passwortaktualisierung fehlgeschlagen!'**
  String get updatePasswordFailed;

  /// No description provided for @passwordNotChanged.
  ///
  /// In de, this message translates to:
  /// **'Das neue Passwort muss sich vom aktuellen unterscheiden.'**
  String get passwordNotChanged;

  /// No description provided for @actualUser.
  ///
  /// In de, this message translates to:
  /// **'Aktueller Benutzer'**
  String get actualUser;

  /// No description provided for @changePassword.
  ///
  /// In de, this message translates to:
  /// **'Passwort ändern'**
  String get changePassword;

  /// No description provided for @noData.
  ///
  /// In de, this message translates to:
  /// **'Keine Datensätze wurden gefunden!'**
  String get noData;

  /// No description provided for @loadFailed.
  ///
  /// In de, this message translates to:
  /// **'Konnte nicht geladen werden.'**
  String get loadFailed;

  /// No description provided for @reload.
  ///
  /// In de, this message translates to:
  /// **'Neu laden'**
  String get reload;

  /// No description provided for @folderUp.
  ///
  /// In de, this message translates to:
  /// **'Eine Ebene höher'**
  String get folderUp;

  /// No description provided for @fastActions.
  ///
  /// In de, this message translates to:
  /// **'Schnellbearbeitung'**
  String get fastActions;

  /// No description provided for @editClient.
  ///
  /// In de, this message translates to:
  /// **'Gerät bearbeiten'**
  String get editClient;

  /// No description provided for @registerClient.
  ///
  /// In de, this message translates to:
  /// **'Gerät registrieren'**
  String get registerClient;

  /// No description provided for @displayName.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get displayName;

  /// No description provided for @invalidDisplayName.
  ///
  /// In de, this message translates to:
  /// **'Bitte geben Sie einen Namen an!'**
  String get invalidDisplayName;

  /// No description provided for @deleteConfirmation.
  ///
  /// In de, this message translates to:
  /// **'Möchten Sie tatsächlich die gewählten Datensätze löschen?'**
  String get deleteConfirmation;

  /// No description provided for @yes.
  ///
  /// In de, this message translates to:
  /// **'Ja'**
  String get yes;

  /// No description provided for @createUser.
  ///
  /// In de, this message translates to:
  /// **'Admin erstellen'**
  String get createUser;

  /// No description provided for @editUser.
  ///
  /// In de, this message translates to:
  /// **'Admin bearbeiten'**
  String get editUser;

  /// No description provided for @notFound.
  ///
  /// In de, this message translates to:
  /// **'Der aufgerufene Datensatz wurde nicht gefunden!'**
  String get notFound;

  /// No description provided for @retrieveTokenFailed.
  ///
  /// In de, this message translates to:
  /// **'Es konnte kein Token geladen werden!'**
  String get retrieveTokenFailed;

  /// No description provided for @connectingToServer.
  ///
  /// In de, this message translates to:
  /// **'Verbindung zum Server wird aufgebaut …'**
  String get connectingToServer;

  /// No description provided for @invalidDeviceName.
  ///
  /// In de, this message translates to:
  /// **'Bitte geben Sie eine Gerätebezeichnung an!'**
  String get invalidDeviceName;

  /// No description provided for @deviceName.
  ///
  /// In de, this message translates to:
  /// **'Gerätebezeichnung'**
  String get deviceName;

  /// No description provided for @lastTokenRefresh.
  ///
  /// In de, this message translates to:
  /// **'Letzte Aktivität: {date}'**
  String lastTokenRefresh(String date);

  /// No description provided for @groups.
  ///
  /// In de, this message translates to:
  /// **'Gruppen'**
  String get groups;

  /// No description provided for @groupName.
  ///
  /// In de, this message translates to:
  /// **'Gruppenname'**
  String get groupName;

  /// No description provided for @createGroup.
  ///
  /// In de, this message translates to:
  /// **'Gruppe erstellen'**
  String get createGroup;

  /// No description provided for @editGroup.
  ///
  /// In de, this message translates to:
  /// **'Gruppe bearbeiten'**
  String get editGroup;

  /// No description provided for @groupIsDefault.
  ///
  /// In de, this message translates to:
  /// **'Standardgruppe'**
  String get groupIsDefault;

  /// No description provided for @groupIsDefaultHint.
  ///
  /// In de, this message translates to:
  /// **'Gruppe wird beim Erstellen neuer Geräte automatisch zugewiesen.'**
  String get groupIsDefaultHint;

  /// No description provided for @invalidGroupName.
  ///
  /// In de, this message translates to:
  /// **'Bitte geben Sie einen Namen an!'**
  String get invalidGroupName;

  /// No description provided for @invalidGroupIsDefault.
  ///
  /// In de, this message translates to:
  /// **'Bitte legen Sie fest, ob die Gruppe eine Standardgruppe ist!'**
  String get invalidGroupIsDefault;

  /// No description provided for @uploading.
  ///
  /// In de, this message translates to:
  /// **'Dateien werden hochgeladen.'**
  String get uploading;

  /// No description provided for @unknown.
  ///
  /// In de, this message translates to:
  /// **'Unbekannt'**
  String get unknown;

  /// No description provided for @date.
  ///
  /// In de, this message translates to:
  /// **'Datum'**
  String get date;

  /// No description provided for @artist.
  ///
  /// In de, this message translates to:
  /// **'Interpret'**
  String get artist;

  /// No description provided for @genre.
  ///
  /// In de, this message translates to:
  /// **'Genre'**
  String get genre;

  /// No description provided for @album.
  ///
  /// In de, this message translates to:
  /// **'Album'**
  String get album;

  /// No description provided for @toLargeFile.
  ///
  /// In de, this message translates to:
  /// **'Datei {fileName} ist zu groß.'**
  String toLargeFile(String fileName);

  /// No description provided for @uploadingFileFailed.
  ///
  /// In de, this message translates to:
  /// **'Beim Hochladen der Datei {fileName} ist ein Fehler aufgetreten: {error}'**
  String uploadingFileFailed(String fileName, String error);

  /// No description provided for @invalidMp3File.
  ///
  /// In de, this message translates to:
  /// **'Datei ist keine gültige Audiodatei.'**
  String get invalidMp3File;

  /// No description provided for @invalidFileNoContent.
  ///
  /// In de, this message translates to:
  /// **'Datei hat keinen Inhalt.'**
  String get invalidFileNoContent;

  /// No description provided for @uploadFolder.
  ///
  /// In de, this message translates to:
  /// **'Ordner hochladen'**
  String get uploadFolder;

  /// No description provided for @uploadFiles.
  ///
  /// In de, this message translates to:
  /// **'Dateien hochladen'**
  String get uploadFiles;

  /// No description provided for @actualConnectionSettings.
  ///
  /// In de, this message translates to:
  /// **'Aktuelle Verbindungseinstellungen'**
  String get actualConnectionSettings;

  /// No description provided for @editRecord.
  ///
  /// In de, this message translates to:
  /// **'Aufnahme bearbeiten'**
  String get editRecord;

  /// No description provided for @title.
  ///
  /// In de, this message translates to:
  /// **'Titel'**
  String get title;

  /// No description provided for @invalidTitle.
  ///
  /// In de, this message translates to:
  /// **'Ein Titel muss angegeben werden.'**
  String get invalidTitle;

  /// No description provided for @uploadFinished.
  ///
  /// In de, this message translates to:
  /// **'Upload abgeschlossen.'**
  String get uploadFinished;

  /// No description provided for @notUploadedFiles.
  ///
  /// In de, this message translates to:
  /// **'Folgende Dateien wurden nicht hochgeladen.'**
  String get notUploadedFiles;

  /// No description provided for @uploadSettings.
  ///
  /// In de, this message translates to:
  /// **'Upload Einstellungen'**
  String get uploadSettings;

  /// No description provided for @compressionRate.
  ///
  /// In de, this message translates to:
  /// **'Bitrate in kbit/s'**
  String get compressionRate;

  /// No description provided for @compressionInfo.
  ///
  /// In de, this message translates to:
  /// **'Kompression erfolgt beim nächsten Upload. Bei leerer Bitrate gelten 192 kbit/s.'**
  String get compressionInfo;

  /// No description provided for @invalidCompressionRate.
  ///
  /// In de, this message translates to:
  /// **'Der Wert muss größer als Null sein.'**
  String get invalidCompressionRate;

  /// No description provided for @version.
  ///
  /// In de, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @back.
  ///
  /// In de, this message translates to:
  /// **'zurück'**
  String get back;

  /// No description provided for @folder.
  ///
  /// In de, this message translates to:
  /// **'Ordner'**
  String get folder;

  /// No description provided for @selectGroups.
  ///
  /// In de, this message translates to:
  /// **'Wählen Sie die Gruppen für die Aufnahmen aus'**
  String get selectGroups;

  /// No description provided for @language.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get language;

  /// No description provided for @defaults.
  ///
  /// In de, this message translates to:
  /// **'Standard'**
  String get defaults;

  /// No description provided for @editBitrates.
  ///
  /// In de, this message translates to:
  /// **'Bitraten verwalten'**
  String get editBitrates;

  /// No description provided for @bitrates.
  ///
  /// In de, this message translates to:
  /// **'Bitraten'**
  String get bitrates;

  /// No description provided for @bitrate.
  ///
  /// In de, this message translates to:
  /// **'Bitrate'**
  String get bitrate;

  /// No description provided for @info.
  ///
  /// In de, this message translates to:
  /// **'Info'**
  String get info;

  /// No description provided for @ok.
  ///
  /// In de, this message translates to:
  /// **'Ok'**
  String get ok;

  /// No description provided for @livestreams.
  ///
  /// In de, this message translates to:
  /// **'Livestreams'**
  String get livestreams;

  /// No description provided for @editLivestream.
  ///
  /// In de, this message translates to:
  /// **'Livestream bearbeiten'**
  String get editLivestream;

  /// No description provided for @createLivestream.
  ///
  /// In de, this message translates to:
  /// **'Livestream erstellen'**
  String get createLivestream;

  /// No description provided for @streamUrl.
  ///
  /// In de, this message translates to:
  /// **'Url zum Livestream'**
  String get streamUrl;

  /// No description provided for @streamUrlHint.
  ///
  /// In de, this message translates to:
  /// **'Interne Url zum Streaming-Endpunkt: http://<adresse>:<port>'**
  String get streamUrlHint;

  /// No description provided for @similarClients.
  ///
  /// In de, this message translates to:
  /// **'Ähnliche Geräte'**
  String get similarClients;

  /// No description provided for @onlyNew.
  ///
  /// In de, this message translates to:
  /// **'Neu'**
  String get onlyNew;

  /// No description provided for @uploadValidation.
  ///
  /// In de, this message translates to:
  /// **'MP3-Tag Validierung'**
  String get uploadValidation;

  /// No description provided for @uploadValidLanguage.
  ///
  /// In de, this message translates to:
  /// **'Sprache ist gesetzt'**
  String get uploadValidLanguage;

  /// No description provided for @uploadValidTitle.
  ///
  /// In de, this message translates to:
  /// **'Titel ist gesetzt'**
  String get uploadValidTitle;

  /// No description provided for @uploadValidNumber.
  ///
  /// In de, this message translates to:
  /// **'Tracknummer ist gesetzt'**
  String get uploadValidNumber;

  /// No description provided for @uploadValidCover.
  ///
  /// In de, this message translates to:
  /// **'Cover ist gesetzt'**
  String get uploadValidCover;

  /// No description provided for @uploadValidArtist.
  ///
  /// In de, this message translates to:
  /// **'Interpret ist gesetzt'**
  String get uploadValidArtist;

  /// No description provided for @uploadValidAlbum.
  ///
  /// In de, this message translates to:
  /// **'Album ist gesetzt'**
  String get uploadValidAlbum;

  /// No description provided for @uploadValidGenre.
  ///
  /// In de, this message translates to:
  /// **'Genre ist gesetzt'**
  String get uploadValidGenre;

  /// No description provided for @uploadValidAlbums.
  ///
  /// In de, this message translates to:
  /// **'Gültige Alben'**
  String get uploadValidAlbums;

  /// No description provided for @uploadValidAlbumInfo.
  ///
  /// In de, this message translates to:
  /// **'Bekannte Alben auswählen oder andere eintippen. Ohne Auswahl sind alle Alben gültig.'**
  String get uploadValidAlbumInfo;

  /// No description provided for @uploadValidGenres.
  ///
  /// In de, this message translates to:
  /// **'Gültige Genres'**
  String get uploadValidGenres;

  /// No description provided for @uploadValidGenreInfo.
  ///
  /// In de, this message translates to:
  /// **'Bekannte Genres auswählen oder andere eintippen. Ohne Auswahl sind alle Genres gültig.'**
  String get uploadValidGenreInfo;

  /// No description provided for @uploadValidFilename.
  ///
  /// In de, this message translates to:
  /// **'Dateinamen Format'**
  String get uploadValidFilename;

  /// No description provided for @uploadValidFilenameInfo.
  ///
  /// In de, this message translates to:
  /// **'Dateiname muss spezielles Format erfüllen. Regex. Standard keine Begrenzung.'**
  String get uploadValidFilenameInfo;

  /// No description provided for @uploadInvalidLanguage.
  ///
  /// In de, this message translates to:
  /// **'Sprache ist nicht gesetzt oder unbekannt.'**
  String get uploadInvalidLanguage;

  /// No description provided for @uploadInvalidAlbum.
  ///
  /// In de, this message translates to:
  /// **'Album ist nicht gesetzt.'**
  String get uploadInvalidAlbum;

  /// No description provided for @uploadInvalidAlbums.
  ///
  /// In de, this message translates to:
  /// **'Album ist ungültig.'**
  String get uploadInvalidAlbums;

  /// No description provided for @uploadInvalidGenre.
  ///
  /// In de, this message translates to:
  /// **'Genre ist nicht gesetzt.'**
  String get uploadInvalidGenre;

  /// No description provided for @uploadInvalidGenres.
  ///
  /// In de, this message translates to:
  /// **'Genre ist ungültig.'**
  String get uploadInvalidGenres;

  /// No description provided for @uploadInvalidArtist.
  ///
  /// In de, this message translates to:
  /// **'Interpret ist nicht gesetzt.'**
  String get uploadInvalidArtist;

  /// No description provided for @uploadInvalidTitle.
  ///
  /// In de, this message translates to:
  /// **'Titel ist nicht gesetzt.'**
  String get uploadInvalidTitle;

  /// No description provided for @uploadInvalidNumber.
  ///
  /// In de, this message translates to:
  /// **'Tracknummer ist nicht gesetzt.'**
  String get uploadInvalidNumber;

  /// No description provided for @uploadInvalidCover.
  ///
  /// In de, this message translates to:
  /// **'Cover ist nicht verfügbar.'**
  String get uploadInvalidCover;

  /// No description provided for @uploadInvalidFilenameFormat.
  ///
  /// In de, this message translates to:
  /// **'Dateiname entspricht nicht erwartetes Format.'**
  String get uploadInvalidFilenameFormat;

  /// No description provided for @uploadValidFailed.
  ///
  /// In de, this message translates to:
  /// **'Beim Hochladen ist ein unerwarteter Fehler aufgetreten.'**
  String get uploadValidFailed;

  /// No description provided for @doNotValidate.
  ///
  /// In de, this message translates to:
  /// **'Nicht überprüfen'**
  String get doNotValidate;

  /// No description provided for @validate.
  ///
  /// In de, this message translates to:
  /// **'Überprüfen'**
  String get validate;

  /// No description provided for @required.
  ///
  /// In de, this message translates to:
  /// **'Pflichtfeld'**
  String get required;

  /// No description provided for @assignTo.
  ///
  /// In de, this message translates to:
  /// **'Zuordnen'**
  String get assignTo;

  /// No description provided for @selectLoaded.
  ///
  /// In de, this message translates to:
  /// **'Alle geladenen Elemente auswählen'**
  String get selectLoaded;

  /// No description provided for @makeUndeletable.
  ///
  /// In de, this message translates to:
  /// **'Nicht löschbar'**
  String get makeUndeletable;

  /// No description provided for @lock.
  ///
  /// In de, this message translates to:
  /// **'Sperren'**
  String get lock;

  /// No description provided for @newUpdate.
  ///
  /// In de, this message translates to:
  /// **'Update installieren?'**
  String get newUpdate;

  /// No description provided for @later.
  ///
  /// In de, this message translates to:
  /// **'Später'**
  String get later;

  /// No description provided for @checkUpdate.
  ///
  /// In de, this message translates to:
  /// **'Neue Funktionen und Verbesserungen prüfen.'**
  String get checkUpdate;

  /// No description provided for @updateInstall.
  ///
  /// In de, this message translates to:
  /// **'Aktualisieren'**
  String get updateInstall;

  /// No description provided for @downloading.
  ///
  /// In de, this message translates to:
  /// **'Herunterladen...'**
  String get downloading;

  /// No description provided for @updateDownloadFailed.
  ///
  /// In de, this message translates to:
  /// **'Download fehlgeschlagen. Versuche es erneut.'**
  String get updateDownloadFailed;

  /// No description provided for @newVersion.
  ///
  /// In de, this message translates to:
  /// **'Eine neue Version {latestVersion} ist verfügbar.'**
  String newVersion(String latestVersion);

  /// No description provided for @oldVersion.
  ///
  /// In de, this message translates to:
  /// **'Du verwendest derzeit die Version {appVersion}.'**
  String oldVersion(String appVersion);

  /// No description provided for @inactive.
  ///
  /// In de, this message translates to:
  /// **'Inaktiv'**
  String get inactive;

  /// No description provided for @clientOnline.
  ///
  /// In de, this message translates to:
  /// **'Online'**
  String get clientOnline;

  /// No description provided for @clientListening.
  ///
  /// In de, this message translates to:
  /// **'Hört gerade'**
  String get clientListening;

  /// No description provided for @cacheSettings.
  ///
  /// In de, this message translates to:
  /// **'Speicherverwaltung'**
  String get cacheSettings;

  /// No description provided for @cacheRemove.
  ///
  /// In de, this message translates to:
  /// **'Cache löschen'**
  String get cacheRemove;

  /// No description provided for @cacheRemoveTime.
  ///
  /// In de, this message translates to:
  /// **'Löschen, nach'**
  String get cacheRemoveTime;

  /// No description provided for @cacheRangeWeek.
  ///
  /// In de, this message translates to:
  /// **'1 Woche'**
  String get cacheRangeWeek;

  /// No description provided for @cacheRangeMonth.
  ///
  /// In de, this message translates to:
  /// **'1 Monat'**
  String get cacheRangeMonth;

  /// No description provided for @cacheRangeYear.
  ///
  /// In de, this message translates to:
  /// **'1 Jahr'**
  String get cacheRangeYear;

  /// No description provided for @cacheRangeNever.
  ///
  /// In de, this message translates to:
  /// **'Nie'**
  String get cacheRangeNever;

  /// No description provided for @cacheCleared.
  ///
  /// In de, this message translates to:
  /// **'Cache wurde erfolgreich gelöscht.'**
  String get cacheCleared;

  /// No description provided for @cacheClearedFailed.
  ///
  /// In de, this message translates to:
  /// **'Cache konnte nicht gelöscht werden.'**
  String get cacheClearedFailed;

  /// No description provided for @instance.
  ///
  /// In de, this message translates to:
  /// **'Instanz'**
  String get instance;

  /// No description provided for @syncUnsupported.
  ///
  /// In de, this message translates to:
  /// **'Der Server unterstützt die Synchronisation nicht. Aktualisiere den Server, um sie zu nutzen.'**
  String get syncUnsupported;

  /// No description provided for @sync.
  ///
  /// In de, this message translates to:
  /// **'Sync'**
  String get sync;

  /// No description provided for @notOwned.
  ///
  /// In de, this message translates to:
  /// **'Eigenschaften können nur von dem Eigentümer \'{owner}\' bearbeitet werden.'**
  String notOwned(String owner);

  /// No description provided for @assignAndRemove.
  ///
  /// In de, this message translates to:
  /// **'Daten übernehmen und löschen.'**
  String get assignAndRemove;

  /// No description provided for @assign.
  ///
  /// In de, this message translates to:
  /// **'Daten übernehmen, altes Gerät behalten.'**
  String get assign;

  /// No description provided for @assignFailed.
  ///
  /// In de, this message translates to:
  /// **'Favoriten und Einstellungen konnten nicht übernommen werden.'**
  String get assignFailed;

  /// No description provided for @peers.
  ///
  /// In de, this message translates to:
  /// **'Instanzen'**
  String get peers;

  /// No description provided for @invitations.
  ///
  /// In de, this message translates to:
  /// **'Einladungen'**
  String get invitations;

  /// No description provided for @audit.
  ///
  /// In de, this message translates to:
  /// **'Protokoll'**
  String get audit;

  /// No description provided for @approve.
  ///
  /// In de, this message translates to:
  /// **'Annehmen'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In de, this message translates to:
  /// **'Ablehnen'**
  String get reject;

  /// No description provided for @close.
  ///
  /// In de, this message translates to:
  /// **'Schließen'**
  String get close;

  /// No description provided for @copy.
  ///
  /// In de, this message translates to:
  /// **'Kopieren'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In de, this message translates to:
  /// **'Kopiert.'**
  String get copied;

  /// No description provided for @unlink.
  ///
  /// In de, this message translates to:
  /// **'Registrierung aufheben'**
  String get unlink;

  /// No description provided for @synchronize.
  ///
  /// In de, this message translates to:
  /// **'Synchronisieren'**
  String get synchronize;

  /// No description provided for @unassigned.
  ///
  /// In de, this message translates to:
  /// **'Nicht zugeordnet'**
  String get unassigned;

  /// No description provided for @recordsOfInstance.
  ///
  /// In de, this message translates to:
  /// **'Aufnahmen von Instanz'**
  String get recordsOfInstance;

  /// No description provided for @peerStateRequested.
  ///
  /// In de, this message translates to:
  /// **'Angefragt'**
  String get peerStateRequested;

  /// No description provided for @peerStatePendingApproval.
  ///
  /// In de, this message translates to:
  /// **'Wartet auf Genehmigung'**
  String get peerStatePendingApproval;

  /// No description provided for @peerStateResponsePending.
  ///
  /// In de, this message translates to:
  /// **'Genehmigt, Rückantwort ausstehend'**
  String get peerStateResponsePending;

  /// No description provided for @peerStateLinked.
  ///
  /// In de, this message translates to:
  /// **'Verknüpft'**
  String get peerStateLinked;

  /// No description provided for @peerStateRejected.
  ///
  /// In de, this message translates to:
  /// **'Abgelehnt'**
  String get peerStateRejected;

  /// No description provided for @peerKeysUpdatedAt.
  ///
  /// In de, this message translates to:
  /// **'Schlüssel zuletzt aktualisiert: {date}'**
  String peerKeysUpdatedAt(String date);

  /// No description provided for @peerPendingApprovalInfo.
  ///
  /// In de, this message translates to:
  /// **'Die Instanz möchte Aufnahmen mit dieser Instanz synchronisieren. Nach dem Annehmen wird der Partner informiert und die Synchronisation gemäß den Regeln aktiviert. Beim Ablehnen wird die Anfrage gelöscht.'**
  String get peerPendingApprovalInfo;

  /// No description provided for @peerRequestedInfo.
  ///
  /// In de, this message translates to:
  /// **'Die Anfrage wurde gesendet und wartet auf die Genehmigung durch den Admin des Partners.'**
  String get peerRequestedInfo;

  /// No description provided for @peerUrl.
  ///
  /// In de, this message translates to:
  /// **'Adresse des Partners'**
  String get peerUrl;

  /// No description provided for @invitationCode.
  ///
  /// In de, this message translates to:
  /// **'Einladungscode'**
  String get invitationCode;

  /// No description provided for @requestRegistration.
  ///
  /// In de, this message translates to:
  /// **'Registrierung anfragen'**
  String get requestRegistration;

  /// No description provided for @requestRegistrationSend.
  ///
  /// In de, this message translates to:
  /// **'Anfragen'**
  String get requestRegistrationSend;

  /// No description provided for @requestRegistrationInfo.
  ///
  /// In de, this message translates to:
  /// **'Gib die HTTPS-Adresse des Partners und den Einladungscode ein, den der Admin des Partners erstellt hat.'**
  String get requestRegistrationInfo;

  /// No description provided for @invitationCreated.
  ///
  /// In de, this message translates to:
  /// **'Einladung erstellt'**
  String get invitationCreated;

  /// No description provided for @invitationInfo.
  ///
  /// In de, this message translates to:
  /// **'Gib Adresse und Code an den Admin des Partners weiter. Der Code kann einmalig bis {date} verwendet werden und wird danach nicht mehr angezeigt.'**
  String invitationInfo(String date);

  /// No description provided for @invitationExpiresAt.
  ///
  /// In de, this message translates to:
  /// **'Gültig bis {date}'**
  String invitationExpiresAt(String date);

  /// No description provided for @outgoingRules.
  ///
  /// In de, this message translates to:
  /// **'Ausgehende Regeln'**
  String get outgoingRules;

  /// No description provided for @incomingRules.
  ///
  /// In de, this message translates to:
  /// **'Eingehende Regeln'**
  String get incomingRules;

  /// No description provided for @outgoingRule.
  ///
  /// In de, this message translates to:
  /// **'Ausgehende Regel'**
  String get outgoingRule;

  /// No description provided for @incomingRule.
  ///
  /// In de, this message translates to:
  /// **'Eingehende Regel'**
  String get incomingRule;

  /// No description provided for @outgoingRulesInfo.
  ///
  /// In de, this message translates to:
  /// **'Eigene Aufnahmen, die zu einer Regel passen, werden an den Partner gesendet. Ohne Regel wird nichts gesendet. Regeln gelten nur für neue Aufnahmen oder bei manueller Synchronisation.'**
  String get outgoingRulesInfo;

  /// No description provided for @incomingRulesInfo.
  ///
  /// In de, this message translates to:
  /// **'Empfangene Aufnahmen werden den Gruppen der spezifischsten passenden Regel zugeordnet. Ohne passende Regel sind sie nicht zugeordnet.'**
  String get incomingRulesInfo;

  /// No description provided for @ruleInfo.
  ///
  /// In de, this message translates to:
  /// **'Mehrere Werte eines Kriteriums sind mit ODER verknüpft, die Kriterien mit UND. Empfangene Aufnahmen werden über den Namen ohne Groß- und Kleinschreibung zugeordnet.'**
  String get ruleInfo;

  /// No description provided for @ruleEmptyMatchesAll.
  ///
  /// In de, this message translates to:
  /// **'Leer passt zu allen.'**
  String get ruleEmptyMatchesAll;

  /// No description provided for @ruleMatchesAll.
  ///
  /// In de, this message translates to:
  /// **'Alle Aufnahmen'**
  String get ruleMatchesAll;

  /// No description provided for @ruleGroups.
  ///
  /// In de, this message translates to:
  /// **'Gruppen für empfangene Aufnahmen'**
  String get ruleGroups;

  /// No description provided for @unlinkTitle.
  ///
  /// In de, this message translates to:
  /// **'Registrierung von {instance} aufheben'**
  String unlinkTitle(String instance);

  /// No description provided for @unlinkInfo.
  ///
  /// In de, this message translates to:
  /// **'Die Synchronisation wird beendet und der Partner wird informiert. Bereits synchronisierte Aufnahmen bleiben erhalten, wenn du sie nicht löschst.'**
  String get unlinkInfo;

  /// No description provided for @unlinkDeleteRecords.
  ///
  /// In de, this message translates to:
  /// **'Synchronisierte Aufnahmen löschen'**
  String get unlinkDeleteRecords;

  /// No description provided for @unlinkDeleteRecordsInfo.
  ///
  /// In de, this message translates to:
  /// **'Alle von {instance} empfangenen Aufnahmen werden hier gelöscht, auch gesperrte. {instance} wird gebeten, die Aufnahmen dieser Instanz zu löschen.'**
  String unlinkDeleteRecordsInfo(String instance);

  /// No description provided for @unlinkKeepRecordsInfo.
  ///
  /// In de, this message translates to:
  /// **'Die von {instance} empfangenen Aufnahmen bleiben hier erhalten und können manuell gelöscht werden.'**
  String unlinkKeepRecordsInfo(String instance);

  /// No description provided for @unlinkLocally.
  ///
  /// In de, this message translates to:
  /// **'Nur lokal aufheben'**
  String get unlinkLocally;

  /// No description provided for @unlinkLocallyInfo.
  ///
  /// In de, this message translates to:
  /// **'{instance} konnte nicht informiert werden. Wenn du die Registrierung nur lokal aufhebst, behält {instance} die Registrierung, bis der Admin des Partners sie entfernt.'**
  String unlinkLocallyInfo(String instance);

  /// No description provided for @unlinkLocallyDeleteInfo.
  ///
  /// In de, this message translates to:
  /// **'{instance} konnte nicht informiert werden. Wenn du die Registrierung nur lokal aufhebst, werden die von {instance} empfangenen Aufnahmen hier gelöscht. Die Aufnahmen dieser Instanz bleiben bei {instance} erhalten.'**
  String unlinkLocallyDeleteInfo(String instance);

  /// No description provided for @registrationReceived.
  ///
  /// In de, this message translates to:
  /// **'Neue Registrierungsanfrage von {instance}.'**
  String registrationReceived(String instance);

  /// No description provided for @syncResult.
  ///
  /// In de, this message translates to:
  /// **'{queued} Übertragungen eingeplant, {skipped} Aufnahmen übersprungen.'**
  String syncResult(int queued, int skipped);

  /// No description provided for @federationDisabled.
  ///
  /// In de, this message translates to:
  /// **'Die Synchronisation ist auf dem Server nicht konfiguriert.'**
  String get federationDisabled;

  /// No description provided for @federationInvalidUrl.
  ///
  /// In de, this message translates to:
  /// **'Die Adresse muss eine gültige HTTPS-Adresse sein.'**
  String get federationInvalidUrl;

  /// No description provided for @federationRemoteUnreachable.
  ///
  /// In de, this message translates to:
  /// **'Der Partner ist nicht erreichbar.'**
  String get federationRemoteUnreachable;

  /// No description provided for @federationRemoteRejected.
  ///
  /// In de, this message translates to:
  /// **'Der Partner hat die Anfrage abgelehnt. Prüfe den Einladungscode.'**
  String get federationRemoteRejected;

  /// No description provided for @federationInvalidDiscovery.
  ///
  /// In de, this message translates to:
  /// **'Der Partner liefert ungültige Informationen.'**
  String get federationInvalidDiscovery;

  /// No description provided for @federationInstanceConflict.
  ///
  /// In de, this message translates to:
  /// **'Eine Instanz mit diesem Namen ist bereits registriert.'**
  String get federationInstanceConflict;

  /// No description provided for @federationInvalidState.
  ///
  /// In de, this message translates to:
  /// **'Die Aktion ist im aktuellen Zustand des Partners nicht möglich.'**
  String get federationInvalidState;

  /// No description provided for @federationInvalidInvitation.
  ///
  /// In de, this message translates to:
  /// **'Der Einladungscode ist ungültig.'**
  String get federationInvalidInvitation;

  /// No description provided for @auditRecords.
  ///
  /// In de, this message translates to:
  /// **'{count} Aufnahmen'**
  String auditRecords(int count);

  /// No description provided for @auditStatus.
  ///
  /// In de, this message translates to:
  /// **'Status'**
  String get auditStatus;

  /// No description provided for @auditSource.
  ///
  /// In de, this message translates to:
  /// **'Quelle'**
  String get auditSource;

  /// No description provided for @auditTarget.
  ///
  /// In de, this message translates to:
  /// **'Ziel'**
  String get auditTarget;

  /// No description provided for @auditTransaction.
  ///
  /// In de, this message translates to:
  /// **'Transaktion'**
  String get auditTransaction;

  /// No description provided for @auditMessage.
  ///
  /// In de, this message translates to:
  /// **'Meldung'**
  String get auditMessage;

  /// No description provided for @auditSuccess.
  ///
  /// In de, this message translates to:
  /// **'Erfolgreich'**
  String get auditSuccess;

  /// No description provided for @auditFailed.
  ///
  /// In de, this message translates to:
  /// **'Fehlgeschlagen'**
  String get auditFailed;

  /// No description provided for @auditSkipped.
  ///
  /// In de, this message translates to:
  /// **'Übersprungen'**
  String get auditSkipped;

  /// No description provided for @auditRegistrationRequested.
  ///
  /// In de, this message translates to:
  /// **'Registrierung angefragt'**
  String get auditRegistrationRequested;

  /// No description provided for @auditRegistrationReceived.
  ///
  /// In de, this message translates to:
  /// **'Registrierungsanfrage erhalten'**
  String get auditRegistrationReceived;

  /// No description provided for @auditRegistrationApproved.
  ///
  /// In de, this message translates to:
  /// **'Registrierung angenommen'**
  String get auditRegistrationApproved;

  /// No description provided for @auditRegistrationRejected.
  ///
  /// In de, this message translates to:
  /// **'Registrierung abgelehnt'**
  String get auditRegistrationRejected;

  /// No description provided for @auditUnlinked.
  ///
  /// In de, this message translates to:
  /// **'Registrierung aufgehoben'**
  String get auditUnlinked;

  /// No description provided for @auditKeysChanged.
  ///
  /// In de, this message translates to:
  /// **'Schlüssel geändert'**
  String get auditKeysChanged;

  /// No description provided for @auditRecordPushed.
  ///
  /// In de, this message translates to:
  /// **'Aufnahme gesendet'**
  String get auditRecordPushed;

  /// No description provided for @auditRecordReceived.
  ///
  /// In de, this message translates to:
  /// **'Aufnahme empfangen'**
  String get auditRecordReceived;

  /// No description provided for @auditRecordUpdated.
  ///
  /// In de, this message translates to:
  /// **'Aufnahme aktualisiert'**
  String get auditRecordUpdated;

  /// No description provided for @auditRecordDeleted.
  ///
  /// In de, this message translates to:
  /// **'Aufnahme gelöscht'**
  String get auditRecordDeleted;

  /// No description provided for @auditRecordsRemoved.
  ///
  /// In de, this message translates to:
  /// **'Aufnahmen entfernt'**
  String get auditRecordsRemoved;

  /// No description provided for @rejectTitle.
  ///
  /// In de, this message translates to:
  /// **'Anfrage von {instance} ablehnen'**
  String rejectTitle(String instance);

  /// No description provided for @rejectInfo.
  ///
  /// In de, this message translates to:
  /// **'{instance} wird über die Ablehnung informiert und die Anfrage wird gelöscht. Ist {instance} nicht erreichbar, wird die Anfrage trotzdem gelöscht. Für eine neue Anfrage braucht {instance} einen neuen Einladungscode.'**
  String rejectInfo(String instance);

  /// No description provided for @auditNewEntries.
  ///
  /// In de, this message translates to:
  /// **'Neue Einträge – neu laden'**
  String get auditNewEntries;

  /// No description provided for @auditRetention.
  ///
  /// In de, this message translates to:
  /// **'Protokoll aufbewahren'**
  String get auditRetention;

  /// No description provided for @auditRetentionInfo.
  ///
  /// In de, this message translates to:
  /// **'Ältere Einträge des Synchronisationsprotokolls werden automatisch gelöscht.'**
  String get auditRetentionInfo;

  /// No description provided for @retentionThreeMonths.
  ///
  /// In de, this message translates to:
  /// **'3 Monate'**
  String get retentionThreeMonths;

  /// No description provided for @retentionSixMonths.
  ///
  /// In de, this message translates to:
  /// **'6 Monate'**
  String get retentionSixMonths;

  /// No description provided for @invitationAddress.
  ///
  /// In de, this message translates to:
  /// **'Adresse dieser Instanz'**
  String get invitationAddress;

  /// No description provided for @rules.
  ///
  /// In de, this message translates to:
  /// **'Regeln'**
  String get rules;

  /// No description provided for @ruleAllInstances.
  ///
  /// In de, this message translates to:
  /// **'Alle Instanzen'**
  String get ruleAllInstances;

  /// No description provided for @ruleEmptyAllInstances.
  ///
  /// In de, this message translates to:
  /// **'Leer gilt für alle Instanzen, auch für später verknüpfte.'**
  String get ruleEmptyAllInstances;

  /// No description provided for @peerNoRules.
  ///
  /// In de, this message translates to:
  /// **'Keine Regel gilt für diese Instanz.'**
  String get peerNoRules;

  /// No description provided for @peerRulesInfo.
  ///
  /// In de, this message translates to:
  /// **'Regeln werden unter Sync → Regeln verwaltet. Auf die Instanz eingegrenzte Regeln haben Vorrang vor Regeln für alle Instanzen.'**
  String get peerRulesInfo;

  /// No description provided for @approveTitle.
  ///
  /// In de, this message translates to:
  /// **'Anfrage von {instance} annehmen'**
  String approveTitle(String instance);

  /// No description provided for @approveInfo.
  ///
  /// In de, this message translates to:
  /// **'{instance} wird informiert und die Synchronisation aktiviert. Ab dann gelten {count} ausgehende Regeln für {instance}: neue eigene Aufnahmen, die dazu passen, werden an {instance} gesendet.'**
  String approveInfo(String instance, int count);

  /// No description provided for @ruleSourceGroups.
  ///
  /// In de, this message translates to:
  /// **'Gruppen der Aufnahmen, die gesendet werden'**
  String get ruleSourceGroups;

  /// No description provided for @receivedFrom.
  ///
  /// In de, this message translates to:
  /// **'Empfangen von {owner}'**
  String receivedFrom(String owner);

  /// No description provided for @syncState.
  ///
  /// In de, this message translates to:
  /// **'Synchronisation'**
  String get syncState;

  /// No description provided for @syncStateReceived.
  ///
  /// In de, this message translates to:
  /// **'Empfangen'**
  String get syncStateReceived;

  /// No description provided for @syncStateSent.
  ///
  /// In de, this message translates to:
  /// **'Gesendet'**
  String get syncStateSent;

  /// No description provided for @syncStateProblem.
  ///
  /// In de, this message translates to:
  /// **'Problem'**
  String get syncStateProblem;

  /// No description provided for @syncStateNone.
  ///
  /// In de, this message translates to:
  /// **'Nicht synchronisiert'**
  String get syncStateNone;

  /// No description provided for @syncProblemWith.
  ///
  /// In de, this message translates to:
  /// **'Synchronisation mit {instance} fehlgeschlagen'**
  String syncProblemWith(String instance);

  /// No description provided for @syncProblemFailed.
  ///
  /// In de, this message translates to:
  /// **'Endgültig fehlgeschlagen. Mit „Synchronisieren“ neu versuchen.'**
  String get syncProblemFailed;

  /// No description provided for @syncProblemRetry.
  ///
  /// In de, this message translates to:
  /// **'Nächster Versuch: {date}'**
  String syncProblemRetry(String date);

  /// No description provided for @syncSentCount.
  ///
  /// In de, this message translates to:
  /// **'An {count} Instanzen gesendet'**
  String syncSentCount(int count);

  /// No description provided for @syncProblemCount.
  ///
  /// In de, this message translates to:
  /// **'{count} Probleme'**
  String syncProblemCount(int count);

  /// No description provided for @auditResult.
  ///
  /// In de, this message translates to:
  /// **'Ergebnis'**
  String get auditResult;

  /// No description provided for @auditDirection.
  ///
  /// In de, this message translates to:
  /// **'Richtung'**
  String get auditDirection;

  /// No description provided for @auditAction.
  ///
  /// In de, this message translates to:
  /// **'Aktion'**
  String get auditAction;

  /// No description provided for @auditIncoming.
  ///
  /// In de, this message translates to:
  /// **'Eingehend'**
  String get auditIncoming;

  /// No description provided for @auditOutgoing.
  ///
  /// In de, this message translates to:
  /// **'Ausgehend'**
  String get auditOutgoing;

  /// No description provided for @auditFilterReset.
  ///
  /// In de, this message translates to:
  /// **'Filter zurücksetzen'**
  String get auditFilterReset;

  /// No description provided for @auditSelectionClear.
  ///
  /// In de, this message translates to:
  /// **'Auswahl aufheben'**
  String get auditSelectionClear;

  /// No description provided for @auditDeleteSelected.
  ///
  /// In de, this message translates to:
  /// **'Ausgewählte löschen'**
  String get auditDeleteSelected;

  /// No description provided for @auditDeleteCount.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Eintrag wird gelöscht.} other{{count} Einträge werden gelöscht.}} Fortfahren?'**
  String auditDeleteCount(int count);

  /// No description provided for @auditFilterRemove.
  ///
  /// In de, this message translates to:
  /// **'Filter entfernen'**
  String get auditFilterRemove;

  /// No description provided for @invitationNew.
  ///
  /// In de, this message translates to:
  /// **'Neue Einladung'**
  String get invitationNew;

  /// No description provided for @invitationNewInfo.
  ///
  /// In de, this message translates to:
  /// **'Es wird ein Einladungscode erstellt, mit dem sich eine Partner-Instanz einmalig registrieren kann.'**
  String get invitationNewInfo;

  /// No description provided for @create.
  ///
  /// In de, this message translates to:
  /// **'Erstellen'**
  String get create;

  /// No description provided for @auditRecordRemoved.
  ///
  /// In de, this message translates to:
  /// **'Aufnahme nicht mehr vorhanden'**
  String get auditRecordRemoved;

  /// No description provided for @auditPending.
  ///
  /// In de, this message translates to:
  /// **'Ausstehend'**
  String get auditPending;

  /// No description provided for @invitationValidity.
  ///
  /// In de, this message translates to:
  /// **'Gültigkeit'**
  String get invitationValidity;

  /// No description provided for @durationHours.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Stunde} other{{count} Stunden}}'**
  String durationHours(int count);

  /// No description provided for @durationDays.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Tag} other{{count} Tage}}'**
  String durationDays(int count);

  /// No description provided for @syncStatePending.
  ///
  /// In de, this message translates to:
  /// **'Wird gesendet'**
  String get syncStatePending;

  /// No description provided for @auditRecordRevoked.
  ///
  /// In de, this message translates to:
  /// **'Synchronisation aufgehoben'**
  String get auditRecordRevoked;

  /// No description provided for @auditAddressChanged.
  ///
  /// In de, this message translates to:
  /// **'Adresse geändert'**
  String get auditAddressChanged;

  /// No description provided for @federationInvalidPeer.
  ///
  /// In de, this message translates to:
  /// **'Eine ausgewählte Instanz ist nicht verknüpft.'**
  String get federationInvalidPeer;

  /// No description provided for @federationUnknownKeys.
  ///
  /// In de, this message translates to:
  /// **'Die Instanz unter der neuen Adresse kann nicht nachweisen, dass sie einen bekannten Schlüssel besitzt. Wurden auch die Schlüssel ersetzt, muss die Verknüpfung aufgehoben und neu angefragt werden.'**
  String get federationUnknownKeys;

  /// No description provided for @revokeSync.
  ///
  /// In de, this message translates to:
  /// **'Synchronisation aufheben'**
  String get revokeSync;

  /// No description provided for @revokeSyncInfo.
  ///
  /// In de, this message translates to:
  /// **'Die Aufnahmen werden bei den ausgewählten Instanzen entfernt und bleiben hier erhalten. Sie werden dorthin nicht mehr automatisch oder über Ordner gesendet, bis sie einzeln wieder synchronisiert werden.'**
  String get revokeSyncInfo;

  /// No description provided for @revokeResult.
  ///
  /// In de, this message translates to:
  /// **'{count} Entfernungen bei Partnern eingeplant.'**
  String revokeResult(int count);

  /// No description provided for @transferPercent.
  ///
  /// In de, this message translates to:
  /// **'{percent} %'**
  String transferPercent(int percent);

  /// No description provided for @transferWaiting.
  ///
  /// In de, this message translates to:
  /// **'Wartet bis {date}'**
  String transferWaiting(String date);

  /// No description provided for @allInstances.
  ///
  /// In de, this message translates to:
  /// **'Alle Instanzen'**
  String get allInstances;

  /// No description provided for @changeAddress.
  ///
  /// In de, this message translates to:
  /// **'Adresse ändern'**
  String get changeAddress;

  /// No description provided for @changeAddressTitle.
  ///
  /// In de, this message translates to:
  /// **'Adresse von {instance} ändern'**
  String changeAddressTitle(String instance);

  /// No description provided for @changeAddressInfo.
  ///
  /// In de, this message translates to:
  /// **'Unter der neuen Adresse muss {instance} mit demselben Namen erreichbar sein und mit einem bekannten Schlüssel signieren. Offene Übertragungen werden danach sofort wiederholt.'**
  String changeAddressInfo(String instance);

  /// No description provided for @addressChanged.
  ///
  /// In de, this message translates to:
  /// **'{instance} ist jetzt unter {url} erreichbar.'**
  String addressChanged(String instance, String url);

  /// No description provided for @syncRevokedAt.
  ///
  /// In de, this message translates to:
  /// **'Synchronisation aufgehoben am {date}'**
  String syncRevokedAt(String date);

  /// No description provided for @syncPendingCount.
  ///
  /// In de, this message translates to:
  /// **'{count} Übertragungen offen'**
  String syncPendingCount(int count);

  /// No description provided for @syncRevokedCount.
  ///
  /// In de, this message translates to:
  /// **'Bei {count} Instanzen aufgehoben'**
  String syncRevokedCount(int count);

  /// No description provided for @changeCover.
  ///
  /// In de, this message translates to:
  /// **'Cover ändern'**
  String get changeCover;

  /// No description provided for @removeCover.
  ///
  /// In de, this message translates to:
  /// **'Cover entfernen'**
  String get removeCover;

  /// No description provided for @invalidCover.
  ///
  /// In de, this message translates to:
  /// **'Das Cover muss ein JPEG- oder PNG-Bild sein und darf nicht größer sein, als der Server erlaubt (standardmäßig 8 MB).'**
  String get invalidCover;

  /// No description provided for @licenses.
  ///
  /// In de, this message translates to:
  /// **'Lizenzen'**
  String get licenses;

  /// No description provided for @announcements.
  ///
  /// In de, this message translates to:
  /// **'Mitteilungen'**
  String get announcements;

  /// No description provided for @createAnnouncement.
  ///
  /// In de, this message translates to:
  /// **'Mitteilung erstellen'**
  String get createAnnouncement;

  /// No description provided for @editAnnouncement.
  ///
  /// In de, this message translates to:
  /// **'Mitteilung bearbeiten'**
  String get editAnnouncement;

  /// No description provided for @announcementsNotSupported.
  ///
  /// In de, this message translates to:
  /// **'Der Server unterstützt keine Mitteilungen. Aktualisieren Sie den Server, um Mitteilungen zu verwenden.'**
  String get announcementsNotSupported;

  /// No description provided for @announcementActive.
  ///
  /// In de, this message translates to:
  /// **'aktiv'**
  String get announcementActive;

  /// No description provided for @announcementTargetInfo.
  ///
  /// In de, this message translates to:
  /// **'Ohne ausgewählte Gruppen und Geräte wird die Mitteilung allen Geräten angezeigt.'**
  String get announcementTargetInfo;

  /// No description provided for @message.
  ///
  /// In de, this message translates to:
  /// **'Nachricht'**
  String get message;

  /// No description provided for @invalidMessage.
  ///
  /// In de, this message translates to:
  /// **'Eine Nachricht muss angegeben werden.'**
  String get invalidMessage;

  /// No description provided for @severity.
  ///
  /// In de, this message translates to:
  /// **'Art'**
  String get severity;

  /// No description provided for @severityInfo.
  ///
  /// In de, this message translates to:
  /// **'Information'**
  String get severityInfo;

  /// No description provided for @severityMaintenance.
  ///
  /// In de, this message translates to:
  /// **'Wartung'**
  String get severityMaintenance;

  /// No description provided for @severityImportant.
  ///
  /// In de, this message translates to:
  /// **'Wichtig'**
  String get severityImportant;

  /// No description provided for @limitPeriod.
  ///
  /// In de, this message translates to:
  /// **'Zeitraum begrenzen'**
  String get limitPeriod;

  /// No description provided for @limitPeriodInfo.
  ///
  /// In de, this message translates to:
  /// **'Die Mitteilung wird nach Ablauf automatisch gelöscht.'**
  String get limitPeriodInfo;

  /// No description provided for @validUntilDeleted.
  ///
  /// In de, this message translates to:
  /// **'Gültig, bis sie gelöscht wird'**
  String get validUntilDeleted;

  /// No description provided for @validFrom.
  ///
  /// In de, this message translates to:
  /// **'Gültig ab'**
  String get validFrom;

  /// No description provided for @validTo.
  ///
  /// In de, this message translates to:
  /// **'Gültig bis'**
  String get validTo;

  /// No description provided for @validFromDate.
  ///
  /// In de, this message translates to:
  /// **'ab {date}'**
  String validFromDate(Object date);

  /// No description provided for @validToDate.
  ///
  /// In de, this message translates to:
  /// **'bis {date}'**
  String validToDate(Object date);

  /// No description provided for @validAlways.
  ///
  /// In de, this message translates to:
  /// **'Unbegrenzt'**
  String get validAlways;

  /// No description provided for @invalidPeriod.
  ///
  /// In de, this message translates to:
  /// **'Das Ende muss nach dem Beginn liegen.'**
  String get invalidPeriod;

  /// No description provided for @noDevicesSelected.
  ///
  /// In de, this message translates to:
  /// **'Keine Geräte ausgewählt'**
  String get noDevicesSelected;

  /// No description provided for @share.
  ///
  /// In de, this message translates to:
  /// **'Teilen'**
  String get share;

  /// No description provided for @shareValidFor.
  ///
  /// In de, this message translates to:
  /// **'Gültigkeit'**
  String get shareValidFor;

  /// No description provided for @shareValid1Hour.
  ///
  /// In de, this message translates to:
  /// **'1 Stunde'**
  String get shareValid1Hour;

  /// No description provided for @shareValid1Day.
  ///
  /// In de, this message translates to:
  /// **'1 Tag'**
  String get shareValid1Day;

  /// No description provided for @shareValid7Days.
  ///
  /// In de, this message translates to:
  /// **'7 Tage'**
  String get shareValid7Days;

  /// No description provided for @shareValid30Days.
  ///
  /// In de, this message translates to:
  /// **'30 Tage'**
  String get shareValid30Days;

  /// No description provided for @shareValid90Days.
  ///
  /// In de, this message translates to:
  /// **'90 Tage'**
  String get shareValid90Days;

  /// No description provided for @shareSingleUse.
  ///
  /// In de, this message translates to:
  /// **'Einmal-Link'**
  String get shareSingleUse;

  /// No description provided for @shareSingleUseHint.
  ///
  /// In de, this message translates to:
  /// **'Der Link kann nur einmal zum Herunterladen geöffnet werden.'**
  String get shareSingleUseHint;

  /// No description provided for @shareAllowListening.
  ///
  /// In de, this message translates to:
  /// **'Anhören im Browser erlauben'**
  String get shareAllowListening;

  /// No description provided for @shareAllowListeningHint.
  ///
  /// In de, this message translates to:
  /// **'Empfänger können die Aufnahmen auf der Share-Seite im Browser anhören.'**
  String get shareAllowListeningHint;

  /// No description provided for @shareListening.
  ///
  /// In de, this message translates to:
  /// **'Anhören erlauben'**
  String get shareListening;

  /// No description provided for @shareUseAsDefault.
  ///
  /// In de, this message translates to:
  /// **'Als Standard verwenden und beim Teilen nicht mehr fragen'**
  String get shareUseAsDefault;

  /// No description provided for @shareLinkCreated.
  ///
  /// In de, this message translates to:
  /// **'Share-Link erstellt'**
  String get shareLinkCreated;

  /// No description provided for @shareLinkHint.
  ///
  /// In de, this message translates to:
  /// **'Wer den Link öffnet, kann die Aufnahmen auch ohne die App herunterladen. Mehrere Aufnahmen werden als ZIP-Archiv bereitgestellt.'**
  String get shareLinkHint;

  /// No description provided for @linkCopied.
  ///
  /// In de, this message translates to:
  /// **'Link kopiert.'**
  String get linkCopied;

  /// No description provided for @shareRulesInfo.
  ///
  /// In de, this message translates to:
  /// **'Clients der gewählten Gruppen dürfen Aufnahmen teilen, die zur Regel passen. Innerhalb eines Kriteriums genügt ein Treffer, zwischen den Kriterien müssen alle zutreffen. Ohne Regel dürfen Clients nicht teilen.'**
  String get shareRulesInfo;

  /// No description provided for @addShareRule.
  ///
  /// In de, this message translates to:
  /// **'Regel erstellen'**
  String get addShareRule;

  /// No description provided for @editShareRule.
  ///
  /// In de, this message translates to:
  /// **'Regel bearbeiten'**
  String get editShareRule;

  /// No description provided for @shareRuleName.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get shareRuleName;

  /// No description provided for @shareRuleNameHint.
  ///
  /// In de, this message translates to:
  /// **'Ohne Namen zeigt die Liste die Genres, Alben und Interpreten der Regel.'**
  String get shareRuleNameHint;

  /// No description provided for @shareRuleNoGroup.
  ///
  /// In de, this message translates to:
  /// **'Jede Regel braucht mindestens eine Gruppe.'**
  String get shareRuleNoGroup;

  /// No description provided for @shareRuleEmpty.
  ///
  /// In de, this message translates to:
  /// **'Jede Regel braucht mindestens ein Genre, Album oder einen Interpreten, oder sie gilt für alle Aufnahmen.'**
  String get shareRuleEmpty;

  /// No description provided for @shareNotSupported.
  ///
  /// In de, this message translates to:
  /// **'Der Server unterstützt kein Teilen. Aktualisieren Sie den Server, um Aufnahmen zu teilen.'**
  String get shareNotSupported;

  /// No description provided for @shareAllRecords.
  ///
  /// In de, this message translates to:
  /// **'Alle Aufnahmen teilen'**
  String get shareAllRecords;

  /// No description provided for @shareAllRecordsInfo.
  ///
  /// In de, this message translates to:
  /// **'Clients der Gruppen dürfen alle Aufnahmen teilen, auf die sie Zugriff haben. Genre, Album und Interpret werden dann nicht berücksichtigt.'**
  String get shareAllRecordsInfo;

  /// No description provided for @shareSettings.
  ///
  /// In de, this message translates to:
  /// **'Share-Links'**
  String get shareSettings;

  /// No description provided for @shareMyLinks.
  ///
  /// In de, this message translates to:
  /// **'Meine aktiven Links'**
  String get shareMyLinks;

  /// No description provided for @shareNoLinks.
  ///
  /// In de, this message translates to:
  /// **'Keine aktiven Links.'**
  String get shareNoLinks;

  /// No description provided for @shareLinkRecords.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Aufnahme} other{{count} Aufnahmen}}'**
  String shareLinkRecords(int count);

  /// No description provided for @shareLinkCreatedAt.
  ///
  /// In de, this message translates to:
  /// **'Erstellt am {date}'**
  String shareLinkCreatedAt(String date);

  /// No description provided for @shareLinkDeleteInfo.
  ///
  /// In de, this message translates to:
  /// **'Der Link wird sofort ungültig. Wer ihn bereits erhalten hat, kann nichts mehr herunterladen.'**
  String get shareLinkDeleteInfo;

  /// No description provided for @shareAdminLinks.
  ///
  /// In de, this message translates to:
  /// **'Meine Links'**
  String get shareAdminLinks;

  /// No description provided for @shareClientLinks.
  ///
  /// In de, this message translates to:
  /// **'Links von Clients'**
  String get shareClientLinks;

  /// No description provided for @shareSearchLinks.
  ///
  /// In de, this message translates to:
  /// **'Such-Links'**
  String get shareSearchLinks;

  /// No description provided for @shareSearchLinksInfo.
  ///
  /// In de, this message translates to:
  /// **'Links zu Suchen enthalten nur ein kurzes Token. Der Server speichert die Filter der Suche, gleiche Suchen erhalten dasselbe Token. Wird ein Link so lange nicht geöffnet, wird er gelöscht und funktioniert nicht mehr.'**
  String get shareSearchLinksInfo;

  /// No description provided for @shareSearchLinkRetention.
  ///
  /// In de, this message translates to:
  /// **'Aufbewahren nach dem letzten Öffnen'**
  String get shareSearchLinkRetention;

  /// No description provided for @shareUserSettingsAllowed.
  ///
  /// In de, this message translates to:
  /// **'Clients wählen die Link-Einstellungen selbst'**
  String get shareUserSettingsAllowed;

  /// No description provided for @shareUserSettingsInfo.
  ///
  /// In de, this message translates to:
  /// **'Aus: Für Links von Clients gelten die folgenden Einstellungen. An: Clients stellen Gültigkeit und Einmal-Link in der App selbst ein.'**
  String get shareUserSettingsInfo;

  /// No description provided for @shareTooMany.
  ///
  /// In de, this message translates to:
  /// **'Ein Link kann höchstens {limit} Aufnahmen enthalten. Wählen Sie weniger Aufnahmen oder einen kleineren Ordner aus und erstellen Sie bei Bedarf mehrere Links.'**
  String shareTooMany(int limit);

  /// No description provided for @sessions.
  ///
  /// In de, this message translates to:
  /// **'Angemeldete Geräte'**
  String get sessions;

  /// No description provided for @sessionThisDevice.
  ///
  /// In de, this message translates to:
  /// **'Dieses Gerät'**
  String get sessionThisDevice;

  /// No description provided for @sessionUnknownDevice.
  ///
  /// In de, this message translates to:
  /// **'Unbekanntes Gerät'**
  String get sessionUnknownDevice;

  /// No description provided for @sessionSignedInAt.
  ///
  /// In de, this message translates to:
  /// **'Angemeldet seit {date}'**
  String sessionSignedInAt(String date);

  /// No description provided for @sessionLastActivity.
  ///
  /// In de, this message translates to:
  /// **'Zuletzt aktiv am {date}'**
  String sessionLastActivity(String date);

  /// No description provided for @sessionEnd.
  ///
  /// In de, this message translates to:
  /// **'Sitzung beenden'**
  String get sessionEnd;

  /// No description provided for @sessionEndInfo.
  ///
  /// In de, this message translates to:
  /// **'Die Sitzung wird beendet. Das Gerät wird spätestens abgemeldet, wenn seine Anmeldung das nächste Mal erneuert wird.'**
  String get sessionEndInfo;

  /// No description provided for @logoutAllDevices.
  ///
  /// In de, this message translates to:
  /// **'Auf allen Geräten abmelden'**
  String get logoutAllDevices;

  /// No description provided for @logoutAllDevicesInfo.
  ///
  /// In de, this message translates to:
  /// **'Alle Sitzungen einschließlich dieser werden beendet. Danach ist auf jedem Gerät eine neue Anmeldung nötig.'**
  String get logoutAllDevicesInfo;

  /// No description provided for @storage.
  ///
  /// In de, this message translates to:
  /// **'Speicher'**
  String get storage;

  /// No description provided for @storageRecords.
  ///
  /// In de, this message translates to:
  /// **'Medien'**
  String get storageRecords;

  /// No description provided for @storageData.
  ///
  /// In de, this message translates to:
  /// **'Server & Datenbank'**
  String get storageData;

  /// No description provided for @storageUsage.
  ///
  /// In de, this message translates to:
  /// **'{used} von {total} belegt ({percent} %)'**
  String storageUsage(String used, String total, String percent);

  /// No description provided for @storageWarningThreshold.
  ///
  /// In de, this message translates to:
  /// **'Warnen ab'**
  String get storageWarningThreshold;

  /// No description provided for @storageWarningThresholdInfo.
  ///
  /// In de, this message translates to:
  /// **'Ab dieser Belegung wird ein Hinweis angezeigt, den Speicher zu erweitern.'**
  String get storageWarningThresholdInfo;

  /// No description provided for @storageFull.
  ///
  /// In de, this message translates to:
  /// **'Speicher „{name}“ ist zu {percent} % belegt. Bitte den Speicher erweitern.'**
  String storageFull(String name, int percent);

  /// No description provided for @assignAndRemoveConfirmation.
  ///
  /// In de, this message translates to:
  /// **'Gruppen sowie auf dem Server gesicherte Favoriten und Einstellungen werden für das neue Gerät übernommen. Danach wird das alte Gerät gelöscht. Fortfahren?'**
  String get assignAndRemoveConfirmation;

  /// No description provided for @favoritesTransferFailed.
  ///
  /// In de, this message translates to:
  /// **'Favoriten und Einstellungen konnten nicht übertragen werden. Das alte Gerät wurde nicht gelöscht.'**
  String get favoritesTransferFailed;

  /// No description provided for @themeMode.
  ///
  /// In de, this message translates to:
  /// **'Modus'**
  String get themeMode;

  /// No description provided for @themeSystem.
  ///
  /// In de, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In de, this message translates to:
  /// **'Hell'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In de, this message translates to:
  /// **'Dunkel'**
  String get themeDark;

  /// No description provided for @colors.
  ///
  /// In de, this message translates to:
  /// **'Farben'**
  String get colors;

  /// No description provided for @paletteWekode.
  ///
  /// In de, this message translates to:
  /// **'Standard'**
  String get paletteWekode;

  /// No description provided for @paletteSystem.
  ///
  /// In de, this message translates to:
  /// **'Systemfarben'**
  String get paletteSystem;

  /// No description provided for @paletteOcean.
  ///
  /// In de, this message translates to:
  /// **'Ozean'**
  String get paletteOcean;

  /// No description provided for @paletteForest.
  ///
  /// In de, this message translates to:
  /// **'Wald'**
  String get paletteForest;

  /// No description provided for @paletteViolet.
  ///
  /// In de, this message translates to:
  /// **'Violett'**
  String get paletteViolet;

  /// No description provided for @paletteCoral.
  ///
  /// In de, this message translates to:
  /// **'Koralle'**
  String get paletteCoral;

  /// No description provided for @paletteAmber.
  ///
  /// In de, this message translates to:
  /// **'Bernstein'**
  String get paletteAmber;

  /// No description provided for @paletteRose.
  ///
  /// In de, this message translates to:
  /// **'Rosé'**
  String get paletteRose;

  /// No description provided for @languageSystem.
  ///
  /// In de, this message translates to:
  /// **'Systemsprache'**
  String get languageSystem;

  /// No description provided for @display.
  ///
  /// In de, this message translates to:
  /// **'Darstellung'**
  String get display;

  /// No description provided for @paletteSky.
  ///
  /// In de, this message translates to:
  /// **'Himmel'**
  String get paletteSky;

  /// No description provided for @paletteIndigo.
  ///
  /// In de, this message translates to:
  /// **'Indigo'**
  String get paletteIndigo;

  /// No description provided for @paletteOlive.
  ///
  /// In de, this message translates to:
  /// **'Olive'**
  String get paletteOlive;

  /// No description provided for @paletteSun.
  ///
  /// In de, this message translates to:
  /// **'Sonne'**
  String get paletteSun;

  /// No description provided for @paletteGraphite.
  ///
  /// In de, this message translates to:
  /// **'Graphit'**
  String get paletteGraphite;

  /// No description provided for @paletteCocoa.
  ///
  /// In de, this message translates to:
  /// **'Kakao'**
  String get paletteCocoa;

  /// No description provided for @statistics.
  ///
  /// In de, this message translates to:
  /// **'Statistik'**
  String get statistics;

  /// No description provided for @statisticsDisabled.
  ///
  /// In de, this message translates to:
  /// **'Statistik ist deaktiviert – in den Einstellungen aktivieren'**
  String get statisticsDisabled;

  /// No description provided for @statisticsEnabled.
  ///
  /// In de, this message translates to:
  /// **'Hörstatistik erfassen'**
  String get statisticsEnabled;

  /// No description provided for @statisticsEnabledInfo.
  ///
  /// In de, this message translates to:
  /// **'Nur anonyme Zähler pro Tag, ohne Zuordnung zu Geräten.'**
  String get statisticsEnabledInfo;

  /// No description provided for @statisticsRetentionDays.
  ///
  /// In de, this message translates to:
  /// **'Tagesgenaue Statistik aufbewahren'**
  String get statisticsRetentionDays;

  /// No description provided for @statisticsRetentionDaysInfo.
  ///
  /// In de, this message translates to:
  /// **'Danach bleiben nur die Summen pro Jahr.'**
  String get statisticsRetentionDaysInfo;

  /// No description provided for @statisticsYears.
  ///
  /// In de, this message translates to:
  /// **'Jahresstatistik aufbewahren'**
  String get statisticsYears;

  /// No description provided for @daysCount.
  ///
  /// In de, this message translates to:
  /// **'{count} Tage'**
  String daysCount(int count);

  /// No description provided for @yearsCount.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Jahr} other{{count} Jahre}}'**
  String yearsCount(int count);

  /// No description provided for @periodCustom.
  ///
  /// In de, this message translates to:
  /// **'Zeitraum'**
  String get periodCustom;

  /// No description provided for @periodYears.
  ///
  /// In de, this message translates to:
  /// **'Jahre'**
  String get periodYears;

  /// No description provided for @kpiPlays.
  ///
  /// In de, this message translates to:
  /// **'Wiedergaben'**
  String get kpiPlays;

  /// No description provided for @kpiListeningTime.
  ///
  /// In de, this message translates to:
  /// **'Hördauer'**
  String get kpiListeningTime;

  /// No description provided for @kpiAveragePlay.
  ///
  /// In de, this message translates to:
  /// **'Ø pro Wiedergabe'**
  String get kpiAveragePlay;

  /// No description provided for @kpiCompleted.
  ///
  /// In de, this message translates to:
  /// **'Bis zum Ende gehört'**
  String get kpiCompleted;

  /// No description provided for @kpiSkipped.
  ///
  /// In de, this message translates to:
  /// **'Übersprungen'**
  String get kpiSkipped;

  /// No description provided for @kpiListeners.
  ///
  /// In de, this message translates to:
  /// **'Ø Hörer pro Tag'**
  String get kpiListeners;

  /// No description provided for @kpiCoverage.
  ///
  /// In de, this message translates to:
  /// **'Katalog gehört'**
  String get kpiCoverage;

  /// No description provided for @kpiLivestreamTime.
  ///
  /// In de, this message translates to:
  /// **'Livestream-Hördauer'**
  String get kpiLivestreamTime;

  /// No description provided for @kpiOnlineNow.
  ///
  /// In de, this message translates to:
  /// **'Gerade online'**
  String get kpiOnlineNow;

  /// No description provided for @kpiListeningNow.
  ///
  /// In de, this message translates to:
  /// **'{count} hören gerade'**
  String kpiListeningNow(int count);

  /// No description provided for @comparedToPrevious.
  ///
  /// In de, this message translates to:
  /// **'{change} zum Vorzeitraum'**
  String comparedToPrevious(String change);

  /// No description provided for @timeline.
  ///
  /// In de, this message translates to:
  /// **'Verlauf'**
  String get timeline;

  /// No description provided for @topLists.
  ///
  /// In de, this message translates to:
  /// **'Top 10'**
  String get topLists;

  /// No description provided for @artists.
  ///
  /// In de, this message translates to:
  /// **'Interpreten'**
  String get artists;

  /// No description provided for @albums.
  ///
  /// In de, this message translates to:
  /// **'Alben'**
  String get albums;

  /// No description provided for @genres.
  ///
  /// In de, this message translates to:
  /// **'Genres'**
  String get genres;

  /// No description provided for @languages.
  ///
  /// In de, this message translates to:
  /// **'Sprachen'**
  String get languages;

  /// No description provided for @similarTitles.
  ///
  /// In de, this message translates to:
  /// **'Ähnliche Titel'**
  String get similarTitles;

  /// No description provided for @metricListeners.
  ///
  /// In de, this message translates to:
  /// **'Ø Hörer'**
  String get metricListeners;

  /// No description provided for @metricLivestreamListeners.
  ///
  /// In de, this message translates to:
  /// **'Ø Live-Hörer'**
  String get metricLivestreamListeners;

  /// No description provided for @peakTimes.
  ///
  /// In de, this message translates to:
  /// **'Hörzeiten'**
  String get peakTimes;

  /// No description provided for @layoutWeekdayHour.
  ///
  /// In de, this message translates to:
  /// **'Wochentag × Stunde'**
  String get layoutWeekdayHour;

  /// No description provided for @layoutMonthWeekday.
  ///
  /// In de, this message translates to:
  /// **'Monat × Wochentag'**
  String get layoutMonthWeekday;

  /// No description provided for @layoutYearMonth.
  ///
  /// In de, this message translates to:
  /// **'Jahr × Monat'**
  String get layoutYearMonth;

  /// No description provided for @unplayedRecords.
  ///
  /// In de, this message translates to:
  /// **'Nie gehört'**
  String get unplayedRecords;

  /// No description provided for @deletedEntry.
  ///
  /// In de, this message translates to:
  /// **'Unbekannt'**
  String get deletedEntry;

  /// No description provided for @variantsCount.
  ///
  /// In de, this message translates to:
  /// **'{count} Versionen'**
  String variantsCount(int count);

  /// No description provided for @statisticsEmpty.
  ///
  /// In de, this message translates to:
  /// **'In diesem Zeitraum wurde noch nichts gehört.'**
  String get statisticsEmpty;

  /// No description provided for @export.
  ///
  /// In de, this message translates to:
  /// **'Exportieren'**
  String get export;

  /// No description provided for @exportPdf.
  ///
  /// In de, this message translates to:
  /// **'PDF-Bericht'**
  String get exportPdf;

  /// No description provided for @exportCsv.
  ///
  /// In de, this message translates to:
  /// **'CSV (Excel)'**
  String get exportCsv;

  /// No description provided for @exportSaved.
  ///
  /// In de, this message translates to:
  /// **'Bericht gespeichert'**
  String get exportSaved;

  /// No description provided for @loadMore.
  ///
  /// In de, this message translates to:
  /// **'Mehr laden'**
  String get loadMore;

  /// No description provided for @heatmapCell.
  ///
  /// In de, this message translates to:
  /// **'Wiedergaben {plays} · Hördauer {time} · Ø {listeners} Hörer'**
  String heatmapCell(String plays, String time, String listeners);

  /// No description provided for @heatmapLivestreamCell.
  ///
  /// In de, this message translates to:
  /// **'Ø {listeners} Live-Hörer'**
  String heatmapLivestreamCell(String listeners);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In de, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, String minutes);

  /// No description provided for @durationMinutesSeconds.
  ///
  /// In de, this message translates to:
  /// **'{minutes}:{seconds} min'**
  String durationMinutesSeconds(String minutes, String seconds);

  /// No description provided for @statisticsPrivacy.
  ///
  /// In de, this message translates to:
  /// **'Anonyme Zähler ohne Bezug zu einzelnen Geräten.'**
  String get statisticsPrivacy;

  /// No description provided for @legendLess.
  ///
  /// In de, this message translates to:
  /// **'weniger'**
  String get legendLess;

  /// No description provided for @legendMore.
  ///
  /// In de, this message translates to:
  /// **'mehr'**
  String get legendMore;

  /// No description provided for @metricSkipRate.
  ///
  /// In de, this message translates to:
  /// **'Abbruchquote'**
  String get metricSkipRate;

  /// No description provided for @skipRateHint.
  ///
  /// In de, this message translates to:
  /// **'Nur Einträge mit mindestens {count} Wiedergaben.'**
  String skipRateHint(int count);

  /// No description provided for @skipRateValue.
  ///
  /// In de, this message translates to:
  /// **'{rate} übersprungen'**
  String skipRateValue(String rate);

  /// No description provided for @trendsTitle.
  ///
  /// In de, this message translates to:
  /// **'Aufsteiger und Absteiger'**
  String get trendsTitle;

  /// No description provided for @trendsRising.
  ///
  /// In de, this message translates to:
  /// **'Aufsteiger'**
  String get trendsRising;

  /// No description provided for @trendsFalling.
  ///
  /// In de, this message translates to:
  /// **'Absteiger'**
  String get trendsFalling;

  /// No description provided for @trendsNone.
  ///
  /// In de, this message translates to:
  /// **'Keine Veränderung zum Vorzeitraum.'**
  String get trendsNone;

  /// No description provided for @discoveredTitle.
  ///
  /// In de, this message translates to:
  /// **'Neu entdeckt'**
  String get discoveredTitle;

  /// No description provided for @discoveredHint.
  ///
  /// In de, this message translates to:
  /// **'Aufnahmen, die in diesem Zeitraum zum ersten Mal gehört wurden.'**
  String get discoveredHint;

  /// No description provided for @discoveredUnknown.
  ///
  /// In de, this message translates to:
  /// **'Vor diesem Zeitraum gibt es noch keine Statistik.'**
  String get discoveredUnknown;

  /// No description provided for @kpiTopTenShare.
  ///
  /// In de, this message translates to:
  /// **'Anteil der Top 10'**
  String get kpiTopTenShare;

  /// No description provided for @kpiTopTenShareNote.
  ///
  /// In de, this message translates to:
  /// **'der Wiedergaben'**
  String get kpiTopTenShareNote;

  /// No description provided for @genreTrendTitle.
  ///
  /// In de, this message translates to:
  /// **'Genre-Verlauf'**
  String get genreTrendTitle;

  /// No description provided for @genreTrendHint.
  ///
  /// In de, this message translates to:
  /// **'Anteil an allen Wiedergaben pro {bucket}.'**
  String genreTrendHint(String bucket);

  /// No description provided for @bucketWeek.
  ///
  /// In de, this message translates to:
  /// **'Woche'**
  String get bucketWeek;

  /// No description provided for @bucketMonth.
  ///
  /// In de, this message translates to:
  /// **'Monat'**
  String get bucketMonth;

  /// No description provided for @bucketYear.
  ///
  /// In de, this message translates to:
  /// **'Jahr'**
  String get bucketYear;

  /// No description provided for @kpiOnlineNowInfo.
  ///
  /// In de, this message translates to:
  /// **'Geräte, die gerade mit dem Server verbunden sind, und wie viele davon gerade etwas abspielen. Nur Geräte, die ihren Online-Status teilen, es können also mehr sein.'**
  String get kpiOnlineNowInfo;

  /// No description provided for @kpiPlaysInfo.
  ///
  /// In de, this message translates to:
  /// **'Veränderung der Wiedergaben von mindestens 10 Sekunden zum Vorzeitraum. Nur Geräte, die ihre Hörstatistik teilen, ohne Offline-Playlists.'**
  String get kpiPlaysInfo;

  /// No description provided for @kpiListeningTimeInfo.
  ///
  /// In de, this message translates to:
  /// **'Veränderung der Hördauer von Aufnahmen zum Vorzeitraum. Nur Geräte, die ihre Hörstatistik teilen.'**
  String get kpiListeningTimeInfo;

  /// No description provided for @kpiAveragePlayInfo.
  ///
  /// In de, this message translates to:
  /// **'Durchschnittliche Hördauer einer Wiedergabe auf Geräten, die ihre Hörstatistik teilen.'**
  String get kpiAveragePlayInfo;

  /// No description provided for @kpiCompletedInfo.
  ///
  /// In de, this message translates to:
  /// **'Anteil der Wiedergaben, die bis zum Ende der Aufnahme liefen.'**
  String get kpiCompletedInfo;

  /// No description provided for @kpiSkippedInfo.
  ///
  /// In de, this message translates to:
  /// **'Anteil der Wiedergaben, die zum nächsten Titel übersprungen wurden.'**
  String get kpiSkippedInfo;

  /// No description provided for @kpiListenersInfo.
  ///
  /// In de, this message translates to:
  /// **'Durchschnittliche Zahl verschiedener Geräte pro Tag, die etwas gestreamt haben, Aufnahmen und Livestreams zusammen. Ein Gerät zählt pro Tag einmal. Der Server zählt sie selbst und vollständig.'**
  String get kpiListenersInfo;

  /// No description provided for @kpiDistinctRecordsInfo.
  ///
  /// In de, this message translates to:
  /// **'Anteil des Katalogs, der gehört wurde. Nur Geräte, die ihre Hörstatistik teilen, der wirkliche Anteil kann höher sein.'**
  String get kpiDistinctRecordsInfo;

  /// No description provided for @kpiLivestreamTimeInfo.
  ///
  /// In de, this message translates to:
  /// **'Gesamte Zeit, in der Clients Livestreams gehört haben. Der Server misst sie jede Minute selbst.'**
  String get kpiLivestreamTimeInfo;

  /// No description provided for @kpiTopTenShareInfo.
  ///
  /// In de, this message translates to:
  /// **'Anteil der Wiedergaben, der auf die zehn meistgehörten Aufnahmen entfällt. Hoch heißt: Es wird immer dasselbe gehört.'**
  String get kpiTopTenShareInfo;

  /// No description provided for @kpiDiscoveredInfo.
  ///
  /// In de, this message translates to:
  /// **'Anteil der gehörten Aufnahmen, die in diesem Zeitraum zum ersten Mal gehört wurden, seit es Statistik gibt. Nur Geräte, die ihre Hörstatistik teilen.'**
  String get kpiDiscoveredInfo;

  /// No description provided for @livestreamServerTooOld.
  ///
  /// In de, this message translates to:
  /// **'Livestreams brauchen Media 4.1.0 oder neuer. Bitte aktualisiere den Server, um Livestreams zu bearbeiten.'**
  String get livestreamServerTooOld;

  /// No description provided for @livestreamStart.
  ///
  /// In de, this message translates to:
  /// **'Livestream starten'**
  String get livestreamStart;

  /// No description provided for @livestreamStop.
  ///
  /// In de, this message translates to:
  /// **'Livestream stoppen'**
  String get livestreamStop;

  /// No description provided for @livestreamListenersInfo.
  ///
  /// In de, this message translates to:
  /// **'{listeners, plural, =1{1 Hörer} other{{listeners} Hörer}}, davon {fallback} über HLS'**
  String livestreamListenersInfo(int listeners, int fallback);

  /// No description provided for @livestreamStateOnline.
  ///
  /// In de, this message translates to:
  /// **'Live'**
  String get livestreamStateOnline;

  /// No description provided for @livestreamStateStandby.
  ///
  /// In de, this message translates to:
  /// **'Bereit'**
  String get livestreamStateStandby;

  /// No description provided for @livestreamStateConnecting.
  ///
  /// In de, this message translates to:
  /// **'Verbindet'**
  String get livestreamStateConnecting;

  /// No description provided for @livestreamStateSourceLost.
  ///
  /// In de, this message translates to:
  /// **'Quelle verloren'**
  String get livestreamStateSourceLost;

  /// No description provided for @livestreamStateError.
  ///
  /// In de, this message translates to:
  /// **'Fehler'**
  String get livestreamStateError;

  /// No description provided for @livestreamStateStopped.
  ///
  /// In de, this message translates to:
  /// **'Gestoppt'**
  String get livestreamStateStopped;

  /// No description provided for @livestreamStateOffline.
  ///
  /// In de, this message translates to:
  /// **'Offline'**
  String get livestreamStateOffline;

  /// No description provided for @livestreamStateWaitingForSender.
  ///
  /// In de, this message translates to:
  /// **'Wartet auf Sender'**
  String get livestreamStateWaitingForSender;

  /// No description provided for @livestreamWaitingForSenderHint.
  ///
  /// In de, this message translates to:
  /// **'Der Livestream ist bereit, aber der Sender ist noch nicht verbunden. Nach einem Stopp versucht OBS es erst nach einer wachsenden Pause von bis zu einer Minute erneut. Beende den Stream in OBS und starte ihn neu, dann ist der Livestream sofort live.'**
  String get livestreamWaitingForSenderHint;

  /// No description provided for @livestreamSource.
  ///
  /// In de, this message translates to:
  /// **'Quelle'**
  String get livestreamSource;

  /// No description provided for @livestreamSourceType.
  ///
  /// In de, this message translates to:
  /// **'Woher kommt der Ton?'**
  String get livestreamSourceType;

  /// No description provided for @livestreamTypeHttpPull.
  ///
  /// In de, this message translates to:
  /// **'Internetradio / Icecast / HLS'**
  String get livestreamTypeHttpPull;

  /// No description provided for @livestreamTypeLocalInput.
  ///
  /// In de, this message translates to:
  /// **'Soundkarte / Mischpult am Server'**
  String get livestreamTypeLocalInput;

  /// No description provided for @livestreamTypeVirtualInput.
  ///
  /// In de, this message translates to:
  /// **'Virtuelle Soundkarte am Server'**
  String get livestreamTypeVirtualInput;

  /// No description provided for @livestreamTypeChannelServer.
  ///
  /// In de, this message translates to:
  /// **'Kanal eines Kanal-Servers'**
  String get livestreamTypeChannelServer;

  /// No description provided for @livestreamTypeWebRtcPull.
  ///
  /// In de, this message translates to:
  /// **'WebRTC-Quelle (WHEP)'**
  String get livestreamTypeWebRtcPull;

  /// No description provided for @livestreamTypeWebRtcPush.
  ///
  /// In de, this message translates to:
  /// **'OBS / Browser / Encoder (WHIP)'**
  String get livestreamTypeWebRtcPush;

  /// No description provided for @livestreamTypeRtspSrtPull.
  ///
  /// In de, this message translates to:
  /// **'Kamera / Encoder abrufen (RTSP, SRT)'**
  String get livestreamTypeRtspSrtPull;

  /// No description provided for @livestreamTypeRtspSrtRtmpPush.
  ///
  /// In de, this message translates to:
  /// **'Encoder sendet an MML (RTMP, SRT)'**
  String get livestreamTypeRtspSrtRtmpPush;

  /// No description provided for @livestreamTypeIcecastPush.
  ///
  /// In de, this message translates to:
  /// **'Sendeprogramm sendet an MML (Icecast, z. B. BUTT)'**
  String get livestreamTypeIcecastPush;

  /// No description provided for @livestreamHelpHttpPull.
  ///
  /// In de, this message translates to:
  /// **'Für Webradios und Streams, die schon im Internet laufen. Du brauchst die Stream-Adresse.'**
  String get livestreamHelpHttpPull;

  /// No description provided for @livestreamHelpLocalInput.
  ///
  /// In de, this message translates to:
  /// **'Für ein Mischpult oder Mikrofon, das am Server angeschlossen ist. Wähle die Soundkarte und die Eingänge.'**
  String get livestreamHelpLocalInput;

  /// No description provided for @livestreamHelpVirtualInput.
  ///
  /// In de, this message translates to:
  /// **'Für Programme auf dem Server, die in eine virtuelle Soundkarte spielen. Wähle die Soundkarte und die Eingänge.'**
  String get livestreamHelpVirtualInput;

  /// No description provided for @livestreamHelpChannelServer.
  ///
  /// In de, this message translates to:
  /// **'Für Kanäle eines Kanal-Servers. Du brauchst dessen Adresse und API-Key, danach wählst du den Kanal.'**
  String get livestreamHelpChannelServer;

  /// No description provided for @livestreamHelpWebRtcPull.
  ///
  /// In de, this message translates to:
  /// **'Für Quellen, die selbst per WHEP senden. Du brauchst die WHEP-Adresse und ggf. ein Token.'**
  String get livestreamHelpWebRtcPull;

  /// No description provided for @livestreamHelpWebRtcPush.
  ///
  /// In de, this message translates to:
  /// **'OBS, ein Browser oder ein Encoder sendet per WHIP an MML. Nach dem Speichern erzeugst du die Zugangsdaten unter „Senden an MML“.'**
  String get livestreamHelpWebRtcPush;

  /// No description provided for @livestreamHelpRtspSrtPull.
  ///
  /// In de, this message translates to:
  /// **'Für Kameras und Encoder, die MML per RTSP oder SRT abholt. Du brauchst die Adresse und ggf. Benutzer und Passwort.'**
  String get livestreamHelpRtspSrtPull;

  /// No description provided for @livestreamHelpRtspSrtRtmpPush.
  ///
  /// In de, this message translates to:
  /// **'Ein Encoder sendet per RTMP oder SRT an MML. Nach dem Speichern erzeugst du die Zugangsdaten unter „Senden an MML“.'**
  String get livestreamHelpRtspSrtRtmpPush;

  /// No description provided for @livestreamHelpIcecastPush.
  ///
  /// In de, this message translates to:
  /// **'Ein Sendeprogramm wie BUTT oder Mixxx sendet wie an einen Icecast-Server. Nach dem Speichern erzeugst du die Zugangsdaten unter „Senden an MML“.'**
  String get livestreamHelpIcecastPush;

  /// No description provided for @livestreamDelayInstant.
  ///
  /// In de, this message translates to:
  /// **'Verzögerung: sofort (unter 0,2 s).'**
  String get livestreamDelayInstant;

  /// No description provided for @livestreamDelayOneSecond.
  ///
  /// In de, this message translates to:
  /// **'Verzögerung: sofort bis 1 s.'**
  String get livestreamDelayOneSecond;

  /// No description provided for @livestreamDelayBelowOneSecond.
  ///
  /// In de, this message translates to:
  /// **'Verzögerung: unter 1 s.'**
  String get livestreamDelayBelowOneSecond;

  /// No description provided for @livestreamDelayAboutOneSecond.
  ///
  /// In de, this message translates to:
  /// **'Verzögerung: ca. 1 s.'**
  String get livestreamDelayAboutOneSecond;

  /// No description provided for @livestreamDelaySource.
  ///
  /// In de, this message translates to:
  /// **'Verzögerung: wie die Quelle, meist 2 bis 10 s.'**
  String get livestreamDelaySource;

  /// No description provided for @livestreamUrl.
  ///
  /// In de, this message translates to:
  /// **'Adresse der Quelle'**
  String get livestreamUrl;

  /// No description provided for @livestreamChannelServerUrl.
  ///
  /// In de, this message translates to:
  /// **'Adresse des Kanal-Servers'**
  String get livestreamChannelServerUrl;

  /// No description provided for @livestreamUrlHint.
  ///
  /// In de, this message translates to:
  /// **'Zugangsdaten in der Adresse werden verschlüsselt gespeichert.'**
  String get livestreamUrlHint;

  /// No description provided for @livestreamHttpWarning.
  ///
  /// In de, this message translates to:
  /// **'Die Zugangsdaten gehen unverschlüsselt über http. Nutze https, wenn die Quelle es kann.'**
  String get livestreamHttpWarning;

  /// No description provided for @livestreamUsername.
  ///
  /// In de, this message translates to:
  /// **'Benutzer'**
  String get livestreamUsername;

  /// No description provided for @livestreamPassword.
  ///
  /// In de, this message translates to:
  /// **'Passwort'**
  String get livestreamPassword;

  /// No description provided for @livestreamPasswordOrPassphrase.
  ///
  /// In de, this message translates to:
  /// **'Passwort oder SRT-Passphrase'**
  String get livestreamPasswordOrPassphrase;

  /// No description provided for @livestreamToken.
  ///
  /// In de, this message translates to:
  /// **'Token'**
  String get livestreamToken;

  /// No description provided for @livestreamApiKey.
  ///
  /// In de, this message translates to:
  /// **'API-Key'**
  String get livestreamApiKey;

  /// No description provided for @livestreamHeaderName.
  ///
  /// In de, this message translates to:
  /// **'Header für das Token'**
  String get livestreamHeaderName;

  /// No description provided for @livestreamHeaderNameHint.
  ///
  /// In de, this message translates to:
  /// **'Leer lassen, um das Token als Bearer-Token zu senden.'**
  String get livestreamHeaderNameHint;

  /// No description provided for @livestreamQueryName.
  ///
  /// In de, this message translates to:
  /// **'Query-Parameter für das Token'**
  String get livestreamQueryName;

  /// No description provided for @livestreamSecretStored.
  ///
  /// In de, this message translates to:
  /// **'Gespeichert. Leer lassen, um es zu behalten.'**
  String get livestreamSecretStored;

  /// No description provided for @livestreamRemoveSecret.
  ///
  /// In de, this message translates to:
  /// **'Gespeicherte Zugangsdaten entfernen'**
  String get livestreamRemoveSecret;

  /// No description provided for @livestreamOnDemand.
  ///
  /// In de, this message translates to:
  /// **'Nur bei Bedarf verbinden'**
  String get livestreamOnDemand;

  /// No description provided for @livestreamOnDemandHint.
  ///
  /// In de, this message translates to:
  /// **'Die Quelle wird erst verbunden, wenn jemand zuhört, und 30 s nach dem letzten Hörer getrennt.'**
  String get livestreamOnDemandHint;

  /// No description provided for @livestreamDevice.
  ///
  /// In de, this message translates to:
  /// **'Soundkarte'**
  String get livestreamDevice;

  /// No description provided for @livestreamNoDevices.
  ///
  /// In de, this message translates to:
  /// **'Am Server ist keine Soundkarte eingebunden. Siehe die Doku zu Soundkarten im Media-Container.'**
  String get livestreamNoDevices;

  /// No description provided for @livestreamNoVirtualDevices.
  ///
  /// In de, this message translates to:
  /// **'Kein Soundserver (PulseAudio oder PipeWire) ist für Media erreichbar. Siehe die Doku zu virtuellen Soundkarten im Media-Container.'**
  String get livestreamNoVirtualDevices;

  /// No description provided for @livestreamInputs.
  ///
  /// In de, this message translates to:
  /// **'Eingänge'**
  String get livestreamInputs;

  /// No description provided for @livestreamInputMono.
  ///
  /// In de, this message translates to:
  /// **'Eingang {input} (Mono)'**
  String livestreamInputMono(Object input);

  /// No description provided for @livestreamInputStereo.
  ///
  /// In de, this message translates to:
  /// **'Eingänge {first}+{second} (Stereo)'**
  String livestreamInputStereo(Object first, Object second);

  /// No description provided for @livestreamChannel.
  ///
  /// In de, this message translates to:
  /// **'Kanal'**
  String get livestreamChannel;

  /// No description provided for @livestreamChannelsLoading.
  ///
  /// In de, this message translates to:
  /// **'Kanäle werden geladen …'**
  String get livestreamChannelsLoading;

  /// No description provided for @livestreamNoChannels.
  ///
  /// In de, this message translates to:
  /// **'Der Kanal-Server hat keine Kanäle.'**
  String get livestreamNoChannels;

  /// No description provided for @livestreamChannelMissing.
  ///
  /// In de, this message translates to:
  /// **'Diesen Kanal gibt es auf dem Kanal-Server nicht mehr. Bitte einen anderen wählen.'**
  String get livestreamChannelMissing;

  /// No description provided for @livestreamUnknownChannel.
  ///
  /// In de, this message translates to:
  /// **'Der Kanal-Server kennt den gewählten Kanal nicht.'**
  String get livestreamUnknownChannel;

  /// No description provided for @livestreamReasonChannelNotLive.
  ///
  /// In de, this message translates to:
  /// **'Der Kanal sendet gerade nicht. Sobald er sendet, wird der Livestream online.'**
  String get livestreamReasonChannelNotLive;

  /// No description provided for @livestreamSecretReenter.
  ///
  /// In de, this message translates to:
  /// **'Für die geänderte Adresse oder Art bitte neu eingeben.'**
  String get livestreamSecretReenter;

  /// No description provided for @livestreamRemoveSecretConfirm.
  ///
  /// In de, this message translates to:
  /// **'Gespeicherte Zugangsdaten jetzt entfernen? Die Quelle wird danach ohne Zugangsdaten verbunden, bis neue gespeichert werden.'**
  String get livestreamRemoveSecretConfirm;

  /// No description provided for @livestreamKind.
  ///
  /// In de, this message translates to:
  /// **'Art'**
  String get livestreamKind;

  /// No description provided for @livestreamKindAudio.
  ///
  /// In de, this message translates to:
  /// **'Nur Ton'**
  String get livestreamKindAudio;

  /// No description provided for @livestreamKindVideo.
  ///
  /// In de, this message translates to:
  /// **'Video mit Ton'**
  String get livestreamKindVideo;

  /// No description provided for @livestreamAudio.
  ///
  /// In de, this message translates to:
  /// **'Audio'**
  String get livestreamAudio;

  /// No description provided for @livestreamVideo.
  ///
  /// In de, this message translates to:
  /// **'Video'**
  String get livestreamVideo;

  /// No description provided for @livestreamListening.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 hört zu} other{{count} hören zu}}'**
  String livestreamListening(num count);

  /// No description provided for @livestreamLiveBadge.
  ///
  /// In de, this message translates to:
  /// **'LIVE'**
  String get livestreamLiveBadge;

  /// No description provided for @livestreamTest.
  ///
  /// In de, this message translates to:
  /// **'Verbindung testen'**
  String get livestreamTest;

  /// No description provided for @livestreamTestOk.
  ///
  /// In de, this message translates to:
  /// **'Die Quelle funktioniert.'**
  String get livestreamTestOk;

  /// No description provided for @livestreamInvalidUrl.
  ///
  /// In de, this message translates to:
  /// **'Bitte eine gültige Adresse eingeben, z. B. https://radio.example.com/stream.'**
  String get livestreamInvalidUrl;

  /// No description provided for @livestreamForbiddenHost.
  ///
  /// In de, this message translates to:
  /// **'Diese Adresse ist nicht erlaubt, z. B. weil sie auf den Server selbst zeigt.'**
  String get livestreamForbiddenHost;

  /// No description provided for @livestreamNoDevice.
  ///
  /// In de, this message translates to:
  /// **'Bitte eine Soundkarte des Servers wählen.'**
  String get livestreamNoDevice;

  /// No description provided for @livestreamInvalidInputs.
  ///
  /// In de, this message translates to:
  /// **'Diese Eingänge hat die Soundkarte nicht.'**
  String get livestreamInvalidInputs;

  /// No description provided for @livestreamNoChannel.
  ///
  /// In de, this message translates to:
  /// **'Bitte einen Kanal wählen.'**
  String get livestreamNoChannel;

  /// No description provided for @livestreamInvalidTokenName.
  ///
  /// In de, this message translates to:
  /// **'Header oder Query-Parameter, nicht beides, und nur Buchstaben, Ziffern und -.'**
  String get livestreamInvalidTokenName;

  /// No description provided for @livestreamNotTestable.
  ///
  /// In de, this message translates to:
  /// **'Diese Quelle lässt sich nicht testen, weil sie selbst an MML sendet.'**
  String get livestreamNotTestable;

  /// No description provided for @livestreamSourceUnreachable.
  ///
  /// In de, this message translates to:
  /// **'Quelle nicht erreichbar.'**
  String get livestreamSourceUnreachable;

  /// No description provided for @livestreamSourceUnauthorized.
  ///
  /// In de, this message translates to:
  /// **'Die Quelle lehnt die Zugangsdaten ab.'**
  String get livestreamSourceUnauthorized;

  /// No description provided for @livestreamInvalidResponse.
  ///
  /// In de, this message translates to:
  /// **'Die Quelle sendet ein Format, das nicht unterstützt wird.'**
  String get livestreamInvalidResponse;

  /// No description provided for @livestreamReasonHostNotFound.
  ///
  /// In de, this message translates to:
  /// **'Der Server „{host}“ wurde nicht gefunden. Prüfe die Adresse auf Tippfehler.'**
  String livestreamReasonHostNotFound(String host);

  /// No description provided for @livestreamReasonConnectionRefused.
  ///
  /// In de, this message translates to:
  /// **'„{host}“ lehnt die Verbindung ab. Prüfe den Port und ob die Quelle gerade sendet.'**
  String livestreamReasonConnectionRefused(String host);

  /// No description provided for @livestreamReasonHostUnreachable.
  ///
  /// In de, this message translates to:
  /// **'„{host}“ ist vom Server aus nicht erreichbar. Prüfe, ob der Server ins Netz der Quelle kommt.'**
  String livestreamReasonHostUnreachable(String host);

  /// No description provided for @livestreamReasonTimeout.
  ///
  /// In de, this message translates to:
  /// **'„{host}“ hat nicht innerhalb von 10 Sekunden geantwortet. Eine Firewall blockiert die Verbindung oder die Quelle ist überlastet.'**
  String livestreamReasonTimeout(String host);

  /// No description provided for @livestreamReasonTlsFailed.
  ///
  /// In de, this message translates to:
  /// **'Die verschlüsselte Verbindung zu „{host}“ ist fehlgeschlagen, meist wegen eines ungültigen oder abgelaufenen Zertifikats.'**
  String livestreamReasonTlsFailed(String host);

  /// No description provided for @livestreamReasonHttpError.
  ///
  /// In de, this message translates to:
  /// **'Die Quelle antwortet mit dem Fehler {status}. Bei 404 stimmt der Pfad nicht, bei 5xx hat die Quelle ein Problem.'**
  String livestreamReasonHttpError(int status);

  /// No description provided for @livestreamReasonTooManyRedirects.
  ///
  /// In de, this message translates to:
  /// **'Die Quelle leitet zu oft weiter. Trage die Adresse ein, unter der der Stream direkt läuft.'**
  String get livestreamReasonTooManyRedirects;

  /// No description provided for @livestreamReasonForbiddenTarget.
  ///
  /// In de, this message translates to:
  /// **'Die Quelle zeigt auf eine Adresse, die der Server nicht aufrufen darf, zum Beispiel ein internes Netz des Servers.'**
  String get livestreamReasonForbiddenTarget;

  /// No description provided for @livestreamReasonUnsupportedFormat.
  ///
  /// In de, this message translates to:
  /// **'Die Quelle sendet „{contentType}“ statt Audio oder Video. Die Adresse zeigt vermutlich auf eine Webseite statt auf den Stream.'**
  String livestreamReasonUnsupportedFormat(String contentType);

  /// No description provided for @livestreamReasonNotAPlaylist.
  ///
  /// In de, this message translates to:
  /// **'Unter der Adresse liegt keine HLS-Playlist (.m3u8), sondern „{contentType}“.'**
  String livestreamReasonNotAPlaylist(String contentType);

  /// No description provided for @livestreamReasonEmptyResponse.
  ///
  /// In de, this message translates to:
  /// **'Die Quelle antwortet ohne Inhalt. Sie sendet gerade nichts.'**
  String get livestreamReasonEmptyResponse;

  /// No description provided for @livestreamUnknownError.
  ///
  /// In de, this message translates to:
  /// **'Unbekannter Fehler. Bitte erneut versuchen.'**
  String get livestreamUnknownError;

  /// No description provided for @livestreamMigrated.
  ///
  /// In de, this message translates to:
  /// **'Dieser Livestream wurde übernommen. Bitte Zugangsdaten der Quelle neu eingeben und speichern.'**
  String get livestreamMigrated;

  /// No description provided for @livestreamPush.
  ///
  /// In de, this message translates to:
  /// **'Senden an MML'**
  String get livestreamPush;

  /// No description provided for @livestreamPushSaveFirst.
  ///
  /// In de, this message translates to:
  /// **'Speichere den Livestream, danach kannst du hier Zugangsdaten zum Senden erzeugen.'**
  String get livestreamPushSaveFirst;

  /// No description provided for @livestreamSourceSaveFirst.
  ///
  /// In de, this message translates to:
  /// **'Die Änderungen an der Quelle sind noch nicht gespeichert. Starten und Anhören nutzen die gespeicherte Quelle, speichere also zuerst. „Verbindung testen“ prüft schon die eingegebenen Daten.'**
  String get livestreamSourceSaveFirst;

  /// No description provided for @livestreamSaveKeepOpen.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get livestreamSaveKeepOpen;

  /// No description provided for @livestreamSaveKeepOpenHint.
  ///
  /// In de, this message translates to:
  /// **'Speichert den Livestream, ohne den Dialog zu schließen.'**
  String get livestreamSaveKeepOpenHint;

  /// No description provided for @livestreamPushNone.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Zugangsdaten zum Senden.'**
  String get livestreamPushNone;

  /// No description provided for @livestreamPushExists.
  ///
  /// In de, this message translates to:
  /// **'Zugangsdaten zum Senden sind vergeben.'**
  String get livestreamPushExists;

  /// No description provided for @livestreamPushCredentials.
  ///
  /// In de, this message translates to:
  /// **'Zugangsdaten'**
  String get livestreamPushCredentials;

  /// No description provided for @livestreamPushCredentialsInfo.
  ///
  /// In de, this message translates to:
  /// **'Das Passwort wird nur beim Erzeugen angezeigt. Neue Zugangsdaten ersetzen die bisherigen.'**
  String get livestreamPushCredentialsInfo;

  /// No description provided for @livestreamPushAddresses.
  ///
  /// In de, this message translates to:
  /// **'Adresse im Sendeprogramm'**
  String get livestreamPushAddresses;

  /// No description provided for @livestreamPushCreate.
  ///
  /// In de, this message translates to:
  /// **'Zugangsdaten erzeugen'**
  String get livestreamPushCreate;

  /// No description provided for @livestreamPushRecreate.
  ///
  /// In de, this message translates to:
  /// **'Neue Zugangsdaten erzeugen'**
  String get livestreamPushRecreate;

  /// No description provided for @livestreamPushRemove.
  ///
  /// In de, this message translates to:
  /// **'Zugangsdaten entfernen'**
  String get livestreamPushRemove;

  /// No description provided for @livestreamPushShownOnce.
  ///
  /// In de, this message translates to:
  /// **'Das Passwort wird nur jetzt angezeigt. Kopiere es in dein Sendeprogramm.'**
  String get livestreamPushShownOnce;

  /// No description provided for @livestreamPushUser.
  ///
  /// In de, this message translates to:
  /// **'Benutzer'**
  String get livestreamPushUser;

  /// No description provided for @livestreamPushPassword.
  ///
  /// In de, this message translates to:
  /// **'Passwort'**
  String get livestreamPushPassword;

  /// No description provided for @livestreamPasswordPlaceholder.
  ///
  /// In de, this message translates to:
  /// **'<Passwort>'**
  String get livestreamPasswordPlaceholder;

  /// No description provided for @livestreamObs.
  ///
  /// In de, this message translates to:
  /// **'OBS (WHIP)'**
  String get livestreamObs;

  /// No description provided for @livestreamObsHint.
  ///
  /// In de, this message translates to:
  /// **'In OBS: Einstellungen → Stream → Dienst „WHIP“, Server = diese Adresse, Bearer-Token = Passwort. DTX im Encoder ausschalten, sonst steigt die Verzögerung nach Stille.'**
  String get livestreamObsHint;

  /// No description provided for @livestreamButt.
  ///
  /// In de, this message translates to:
  /// **'BUTT / Icecast'**
  String get livestreamButt;

  /// No description provided for @livestreamButtHint.
  ///
  /// In de, this message translates to:
  /// **'Servertyp Icecast, Adresse und Port aus dieser Adresse, Mount ingest/<ID>, Benutzer source, Passwort wie oben, TLS an.'**
  String get livestreamButtHint;

  /// No description provided for @livestreamRtmp.
  ///
  /// In de, this message translates to:
  /// **'RTMP'**
  String get livestreamRtmp;

  /// No description provided for @livestreamSrt.
  ///
  /// In de, this message translates to:
  /// **'SRT'**
  String get livestreamSrt;

  /// No description provided for @livestreamNoIngest.
  ///
  /// In de, this message translates to:
  /// **'Für diesen Weg ist auf dem Server nichts eingeschaltet. RTMP und SRT werden im Deployment freigeschaltet.'**
  String get livestreamNoIngest;

  /// No description provided for @livestreamDiagnostics.
  ///
  /// In de, this message translates to:
  /// **'Zustand'**
  String get livestreamDiagnostics;

  /// No description provided for @livestreamRestarts.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{Keine Neustarts heute} =1{1 Neustart heute} other{{count} Neustarts heute}}'**
  String livestreamRestarts(num count);

  /// No description provided for @livestreamLastError.
  ///
  /// In de, this message translates to:
  /// **'Letzter Fehler'**
  String get livestreamLastError;

  /// No description provided for @livestreamPreviewListen.
  ///
  /// In de, this message translates to:
  /// **'Anhören'**
  String get livestreamPreviewListen;

  /// No description provided for @livestreamPreviewWatch.
  ///
  /// In de, this message translates to:
  /// **'Ansehen'**
  String get livestreamPreviewWatch;

  /// No description provided for @livestreamPreviewStop.
  ///
  /// In de, this message translates to:
  /// **'Anhören beenden'**
  String get livestreamPreviewStop;

  /// No description provided for @livestreamPreviewOffline.
  ///
  /// In de, this message translates to:
  /// **'Der Livestream sendet gerade nicht.'**
  String get livestreamPreviewOffline;

  /// No description provided for @livestreamPreviewFailed.
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung zum Livestream.'**
  String get livestreamPreviewFailed;

  /// No description provided for @livestreamPreviewUnavailable.
  ///
  /// In de, this message translates to:
  /// **'Anhören ist auf diesem System nicht möglich. Die Pegelanzeige zeigt, ob Ton ankommt.'**
  String get livestreamPreviewUnavailable;

  /// No description provided for @statisticsLivestreams.
  ///
  /// In de, this message translates to:
  /// **'Livestreams'**
  String get statisticsLivestreams;

  /// No description provided for @livestreamPeak.
  ///
  /// In de, this message translates to:
  /// **'Spitze'**
  String get livestreamPeak;

  /// No description provided for @livestreamAverageListeners.
  ///
  /// In de, this message translates to:
  /// **'Ø gleichzeitig'**
  String get livestreamAverageListeners;

  /// No description provided for @livestreamClientsPerDay.
  ///
  /// In de, this message translates to:
  /// **'Ø Geräte pro Tag'**
  String get livestreamClientsPerDay;

  /// No description provided for @livestreamTimePerClient.
  ///
  /// In de, this message translates to:
  /// **'Ø Hörzeit pro Gerät und Tag'**
  String get livestreamTimePerClient;

  /// No description provided for @livestreamHlsShare.
  ///
  /// In de, this message translates to:
  /// **'Anteil HLS'**
  String get livestreamHlsShare;

  /// No description provided for @livestreamAvailability.
  ///
  /// In de, this message translates to:
  /// **'Verfügbarkeit'**
  String get livestreamAvailability;

  /// No description provided for @livestreamDeleted.
  ///
  /// In de, this message translates to:
  /// **'Gelöschter Livestream'**
  String get livestreamDeleted;

  /// No description provided for @durationDaysDecimal.
  ///
  /// In de, this message translates to:
  /// **'{days} Tage'**
  String durationDaysDecimal(Object days);

  /// No description provided for @statisticsClients.
  ///
  /// In de, this message translates to:
  /// **'Geräte'**
  String get statisticsClients;

  /// No description provided for @statisticsOverview.
  ///
  /// In de, this message translates to:
  /// **'Übersicht'**
  String get statisticsOverview;

  /// No description provided for @statisticsListening.
  ///
  /// In de, this message translates to:
  /// **'Hören'**
  String get statisticsListening;

  /// No description provided for @clientsCourse.
  ///
  /// In de, this message translates to:
  /// **'Geräte im Verlauf'**
  String get clientsCourse;

  /// No description provided for @clientsChanges.
  ///
  /// In de, this message translates to:
  /// **'Registriert und gelöscht'**
  String get clientsChanges;

  /// No description provided for @clientsTotal.
  ///
  /// In de, this message translates to:
  /// **'Registrierte Geräte'**
  String get clientsTotal;

  /// No description provided for @clientsTotalInfo.
  ///
  /// In de, this message translates to:
  /// **'Alle Geräte, die zurzeit registriert sind.'**
  String get clientsTotalInfo;

  /// No description provided for @clientsActive.
  ///
  /// In de, this message translates to:
  /// **'Aktive Geräte'**
  String get clientsActive;

  /// No description provided for @clientsActiveInfo.
  ///
  /// In de, this message translates to:
  /// **'Geräte, die sich in den letzten {days} Tagen beim Server gemeldet haben.'**
  String clientsActiveInfo(int days);

  /// No description provided for @clientsActivePerDay.
  ///
  /// In de, this message translates to:
  /// **'Aktiv am Tag'**
  String get clientsActivePerDay;

  /// No description provided for @clientsRegistered.
  ///
  /// In de, this message translates to:
  /// **'Neu registriert'**
  String get clientsRegistered;

  /// No description provided for @clientsRegisteredInfo.
  ///
  /// In de, this message translates to:
  /// **'Geräte, die im Zeitraum registriert wurden.'**
  String get clientsRegisteredInfo;

  /// No description provided for @clientsDeleted.
  ///
  /// In de, this message translates to:
  /// **'Gelöscht'**
  String get clientsDeleted;

  /// No description provided for @clientsDeletedInfo.
  ///
  /// In de, this message translates to:
  /// **'Geräte, die im Zeitraum gelöscht wurden, vom Administrator oder durch Löschen der Registrierung in der App.'**
  String get clientsDeletedInfo;

  /// No description provided for @clientsDeletedNote.
  ///
  /// In de, this message translates to:
  /// **'{admin} Administrator, {client} selbst'**
  String clientsDeletedNote(int admin, int client);

  /// No description provided for @clientsDeletedByAdmin.
  ///
  /// In de, this message translates to:
  /// **'Vom Administrator gelöscht'**
  String get clientsDeletedByAdmin;

  /// No description provided for @clientsDeletedByClient.
  ///
  /// In de, this message translates to:
  /// **'Registrierung selbst gelöscht'**
  String get clientsDeletedByClient;

  /// No description provided for @clientsCountedSince.
  ///
  /// In de, this message translates to:
  /// **'Löschungen und aktive Geräte pro Tag werden seit {date} gezählt.'**
  String clientsCountedSince(String date);

  /// No description provided for @clientsCountedSinceUnknown.
  ///
  /// In de, this message translates to:
  /// **'Löschungen und aktive Geräte pro Tag werden ab jetzt gezählt.'**
  String get clientsCountedSinceUnknown;

  /// No description provided for @aiNavigation.
  ///
  /// In de, this message translates to:
  /// **'KI'**
  String get aiNavigation;

  /// No description provided for @aiProcessing.
  ///
  /// In de, this message translates to:
  /// **'KI-Aufbereitung'**
  String get aiProcessing;

  /// No description provided for @aiProcessingInfo.
  ///
  /// In de, this message translates to:
  /// **'Modelle, Titel und semantische Suche einstellen'**
  String get aiProcessingInfo;

  /// No description provided for @aiEnabled.
  ///
  /// In de, this message translates to:
  /// **'KI-Funktionen verwenden'**
  String get aiEnabled;

  /// No description provided for @aiEnabledInfo.
  ///
  /// In de, this message translates to:
  /// **'Transkription, Aufbereitung, Vorschläge und semantische Suche. Audio und Text werden dazu an die eingestellten Endpunkte gesendet.'**
  String get aiEnabledInfo;

  /// No description provided for @aiTitleGeneration.
  ///
  /// In de, this message translates to:
  /// **'Titel generieren'**
  String get aiTitleGeneration;

  /// No description provided for @aiTitleGenerationInfo.
  ///
  /// In de, this message translates to:
  /// **'Für Dateien ohne Titel, mit höchstens 7 Wörtern aus dem Inhalt statt des Dateinamens.'**
  String get aiTitleGenerationInfo;

  /// No description provided for @aiTranscription.
  ///
  /// In de, this message translates to:
  /// **'Transkription'**
  String get aiTranscription;

  /// No description provided for @aiPreparation.
  ///
  /// In de, this message translates to:
  /// **'Aufbereitung'**
  String get aiPreparation;

  /// No description provided for @aiSemanticSearch.
  ///
  /// In de, this message translates to:
  /// **'Semantische Suche'**
  String get aiSemanticSearch;

  /// No description provided for @aiSharedApi.
  ///
  /// In de, this message translates to:
  /// **'Gemeinsamer Endpunkt'**
  String get aiSharedApi;

  /// No description provided for @aiSharedApiInfo.
  ///
  /// In de, this message translates to:
  /// **'Endpunkt und API-Key gelten für alle Bereiche ohne eigenen Endpunkt. Die Modelle wählen Sie in den einzelnen Bereichen.'**
  String get aiSharedApiInfo;

  /// No description provided for @aiSharedApiHint.
  ///
  /// In de, this message translates to:
  /// **'Leer lassen, um den gemeinsamen Endpunkt aus „Allgemein“ zu verwenden.'**
  String get aiSharedApiHint;

  /// No description provided for @aiEndpoint.
  ///
  /// In de, this message translates to:
  /// **'Endpunkt (Basis-URL)'**
  String get aiEndpoint;

  /// No description provided for @aiEndpointHint.
  ///
  /// In de, this message translates to:
  /// **'OpenAI-kompatibel, z. B. http://192.168.1.5:8000'**
  String get aiEndpointHint;

  /// No description provided for @aiModel.
  ///
  /// In de, this message translates to:
  /// **'Modell'**
  String get aiModel;

  /// No description provided for @aiApiKey.
  ///
  /// In de, this message translates to:
  /// **'API-Key'**
  String get aiApiKey;

  /// No description provided for @aiApiKeyStored.
  ///
  /// In de, this message translates to:
  /// **'Gespeichert – leer lassen, um ihn zu behalten'**
  String get aiApiKeyStored;

  /// No description provided for @aiRemoveKey.
  ///
  /// In de, this message translates to:
  /// **'API-Key entfernen'**
  String get aiRemoveKey;

  /// No description provided for @aiLanguage.
  ///
  /// In de, this message translates to:
  /// **'Sprache (optional, z. B. de)'**
  String get aiLanguage;

  /// No description provided for @aiContextTokens.
  ///
  /// In de, this message translates to:
  /// **'Kontextfenster (Tokens)'**
  String get aiContextTokens;

  /// No description provided for @aiContextTokensInfo.
  ///
  /// In de, this message translates to:
  /// **'Größe des Kontextfensters des Modells. Lange Aufnahmen werden in Teilen aufbereitet, die hineinpassen, ohne dass Text abgeschnitten wird.'**
  String get aiContextTokensInfo;

  /// No description provided for @aiReasoning.
  ///
  /// In de, this message translates to:
  /// **'Denkaufwand'**
  String get aiReasoning;

  /// No description provided for @aiReasoningDefault.
  ///
  /// In de, this message translates to:
  /// **'Modellstandard'**
  String get aiReasoningDefault;

  /// No description provided for @aiReasoningEffort.
  ///
  /// In de, this message translates to:
  /// **'Stufe'**
  String get aiReasoningEffort;

  /// No description provided for @aiReasoningToggle.
  ///
  /// In de, this message translates to:
  /// **'Thinking an/aus'**
  String get aiReasoningToggle;

  /// No description provided for @aiReasoningEnabled.
  ///
  /// In de, this message translates to:
  /// **'Thinking aktivieren'**
  String get aiReasoningEnabled;

  /// No description provided for @aiReasoningInfo.
  ///
  /// In de, this message translates to:
  /// **'Nicht jedes Modell unterstützt jede Stufe. Der Verbindungstest prüft die eingegebene Einstellung.'**
  String get aiReasoningInfo;

  /// No description provided for @aiSemanticThreshold.
  ///
  /// In de, this message translates to:
  /// **'Mindestähnlichkeit'**
  String get aiSemanticThreshold;

  /// No description provided for @aiVectorStoreMissing.
  ///
  /// In de, this message translates to:
  /// **'Die Datenbank bietet kein pgvector. Die semantische Suche ist nicht verfügbar.'**
  String get aiVectorStoreMissing;

  /// No description provided for @aiTest.
  ///
  /// In de, this message translates to:
  /// **'Verbindung testen'**
  String get aiTest;

  /// No description provided for @aiTestInfo.
  ///
  /// In de, this message translates to:
  /// **'Getestet werden die eingegebenen Werte, ohne sie zu speichern.'**
  String get aiTestInfo;

  /// No description provided for @aiTestSuccess.
  ///
  /// In de, this message translates to:
  /// **'Verbindung erfolgreich'**
  String get aiTestSuccess;

  /// No description provided for @aiTestRateLimited.
  ///
  /// In de, this message translates to:
  /// **'Erreichbar, aber der Anbieter begrenzt gerade die Anfragen: {message}'**
  String aiTestRateLimited(String message);

  /// No description provided for @aiTestFailed.
  ///
  /// In de, this message translates to:
  /// **'Verbindung fehlgeschlagen: {message}'**
  String aiTestFailed(String message);

  /// No description provided for @aiInvalidUrl.
  ///
  /// In de, this message translates to:
  /// **'Bitte geben Sie eine http- oder https-URL eines Servers ein. localhost und die Dienste von MML sind nicht erlaubt.'**
  String get aiInvalidUrl;

  /// No description provided for @aiInvalidLanguage.
  ///
  /// In de, this message translates to:
  /// **'Bitte geben Sie einen Sprachcode aus 2–3 Kleinbuchstaben ein'**
  String get aiInvalidLanguage;

  /// No description provided for @aiGenres.
  ///
  /// In de, this message translates to:
  /// **'Genres'**
  String get aiGenres;

  /// No description provided for @aiTemplates.
  ///
  /// In de, this message translates to:
  /// **'Vorlagen'**
  String get aiTemplates;

  /// No description provided for @aiJobs.
  ///
  /// In de, this message translates to:
  /// **'Aufträge'**
  String get aiJobs;

  /// No description provided for @aiWithoutGenre.
  ///
  /// In de, this message translates to:
  /// **'Ohne Genre'**
  String get aiWithoutGenre;

  /// No description provided for @aiTranscribe.
  ///
  /// In de, this message translates to:
  /// **'Transkribieren'**
  String get aiTranscribe;

  /// No description provided for @aiNoPrompt.
  ///
  /// In de, this message translates to:
  /// **'Nur transkribieren'**
  String get aiNoPrompt;

  /// No description provided for @aiCustomPrompt.
  ///
  /// In de, this message translates to:
  /// **'Eigener Prompt'**
  String get aiCustomPrompt;

  /// No description provided for @aiTemplateName.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get aiTemplateName;

  /// No description provided for @aiPrompt.
  ///
  /// In de, this message translates to:
  /// **'Prompt'**
  String get aiPrompt;

  /// No description provided for @aiBuiltIn.
  ///
  /// In de, this message translates to:
  /// **'Vorgegeben'**
  String get aiBuiltIn;

  /// No description provided for @aiAddTemplate.
  ///
  /// In de, this message translates to:
  /// **'Vorlage erstellen'**
  String get aiAddTemplate;

  /// No description provided for @aiEditTemplate.
  ///
  /// In de, this message translates to:
  /// **'Vorlage bearbeiten'**
  String get aiEditTemplate;

  /// No description provided for @aiEditGenre.
  ///
  /// In de, this message translates to:
  /// **'Genre bearbeiten'**
  String get aiEditGenre;

  /// No description provided for @showInstance.
  ///
  /// In de, this message translates to:
  /// **'Instanz anzeigen'**
  String get showInstance;

  /// No description provided for @createRule.
  ///
  /// In de, this message translates to:
  /// **'Regel erstellen'**
  String get createRule;

  /// No description provided for @editIncomingRule.
  ///
  /// In de, this message translates to:
  /// **'Eingehende Regel bearbeiten'**
  String get editIncomingRule;

  /// No description provided for @editOutgoingRule.
  ///
  /// In de, this message translates to:
  /// **'Ausgehende Regel bearbeiten'**
  String get editOutgoingRule;

  /// No description provided for @aiShowTemplate.
  ///
  /// In de, this message translates to:
  /// **'Vorlage anzeigen'**
  String get aiShowTemplate;

  /// No description provided for @aiBackfill.
  ///
  /// In de, this message translates to:
  /// **'Bestehende Aufnahmen verarbeiten'**
  String get aiBackfill;

  /// No description provided for @aiBackfillDone.
  ///
  /// In de, this message translates to:
  /// **'{count} Aufnahmen werden verarbeitet'**
  String aiBackfillDone(int count);

  /// No description provided for @aiFailedOnly.
  ///
  /// In de, this message translates to:
  /// **'Nur fehlgeschlagene'**
  String get aiFailedOnly;

  /// No description provided for @aiStepTranscribe.
  ///
  /// In de, this message translates to:
  /// **'Transkription'**
  String get aiStepTranscribe;

  /// No description provided for @aiStepPrepare.
  ///
  /// In de, this message translates to:
  /// **'Aufbereitung'**
  String get aiStepPrepare;

  /// No description provided for @aiStepTitle.
  ///
  /// In de, this message translates to:
  /// **'Titel'**
  String get aiStepTitle;

  /// No description provided for @aiStepEmbed.
  ///
  /// In de, this message translates to:
  /// **'Suchindex'**
  String get aiStepEmbed;

  /// No description provided for @aiJobRunning.
  ///
  /// In de, this message translates to:
  /// **'Läuft'**
  String get aiJobRunning;

  /// No description provided for @aiJobFailed.
  ///
  /// In de, this message translates to:
  /// **'Fehlgeschlagen'**
  String get aiJobFailed;

  /// No description provided for @aiJobPending.
  ///
  /// In de, this message translates to:
  /// **'Wartet'**
  String get aiJobPending;

  /// No description provided for @aiJobRetrying.
  ///
  /// In de, this message translates to:
  /// **'Wird wiederholt'**
  String get aiJobRetrying;

  /// No description provided for @aiJobStateFilter.
  ///
  /// In de, this message translates to:
  /// **'Status'**
  String get aiJobStateFilter;

  /// No description provided for @aiJobStepFilter.
  ///
  /// In de, this message translates to:
  /// **'Schritt'**
  String get aiJobStepFilter;

  /// No description provided for @aiRetry.
  ///
  /// In de, this message translates to:
  /// **'Erneut versuchen'**
  String get aiRetry;

  /// No description provided for @transcript.
  ///
  /// In de, this message translates to:
  /// **'Transkript'**
  String get transcript;

  /// No description provided for @transcriptPrepared.
  ///
  /// In de, this message translates to:
  /// **'Aufbereitet'**
  String get transcriptPrepared;

  /// No description provided for @transcriptRaw.
  ///
  /// In de, this message translates to:
  /// **'Original'**
  String get transcriptRaw;

  /// No description provided for @transcriptEdited.
  ///
  /// In de, this message translates to:
  /// **'Von einem Admin bearbeitet'**
  String get transcriptEdited;

  /// No description provided for @transcriptNone.
  ///
  /// In de, this message translates to:
  /// **'Noch kein Transkript vorhanden. Sie können es selbst eingeben oder die Aufnahme verarbeiten lassen.'**
  String get transcriptNone;

  /// No description provided for @transcriptReprocess.
  ///
  /// In de, this message translates to:
  /// **'Neu verarbeiten'**
  String get transcriptReprocess;

  /// No description provided for @transcriptReprocessQuestion.
  ///
  /// In de, this message translates to:
  /// **'Transkript neu erstellen? Ihre Änderungen am Transkript werden ersetzt.'**
  String get transcriptReprocessQuestion;

  /// No description provided for @transcriptReprocessStarted.
  ///
  /// In de, this message translates to:
  /// **'Die Aufnahme wird neu verarbeitet'**
  String get transcriptReprocessStarted;

  /// No description provided for @aiInvalidContext.
  ///
  /// In de, this message translates to:
  /// **'Bitte geben Sie eine Zahl zwischen 2048 und 2000000 ein'**
  String get aiInvalidContext;

  /// No description provided for @aiInvalidThreshold.
  ///
  /// In de, this message translates to:
  /// **'Bitte geben Sie einen Wert zwischen 0,05 und 0,95 ein'**
  String get aiInvalidThreshold;

  /// No description provided for @aiRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte geben Sie einen Text ein'**
  String get aiRequired;

  /// No description provided for @aiSummarize.
  ///
  /// In de, this message translates to:
  /// **'Text zusammenfassen'**
  String get aiSummarize;

  /// No description provided for @aiSummarizeInfo.
  ///
  /// In de, this message translates to:
  /// **'Aus: Der ganze Text bleibt erhalten und wird nur gegliedert und korrigiert, z. B. Liedtexte und Gedichte. Es wird geprüft, dass nichts fehlt oder doppelt ist. An: Der Text wird verdichtet, z. B. eine Rede zu Zusammenfassung, rotem Faden und Zitaten; lange Aufnahmen ergeben eine gemeinsame Zusammenfassung.'**
  String get aiSummarizeInfo;

  /// No description provided for @aiNotTranscribed.
  ///
  /// In de, this message translates to:
  /// **'Nicht transkribiert'**
  String get aiNotTranscribed;

  /// No description provided for @aiAttempts.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Fehlversuch} other{{count} Fehlversuche}}'**
  String aiAttempts(int count);

  /// No description provided for @aiDeleteTemplatesQuestion.
  ///
  /// In de, this message translates to:
  /// **'Die ausgewählten Vorlagen löschen? Genres mit diesen Vorlagen werden danach nur transkribiert.'**
  String get aiDeleteTemplatesQuestion;

  /// No description provided for @transcriptExportPdf.
  ///
  /// In de, this message translates to:
  /// **'Als PDF exportieren'**
  String get transcriptExportPdf;

  /// No description provided for @transcriptExported.
  ///
  /// In de, this message translates to:
  /// **'Transkript gespeichert'**
  String get transcriptExported;

  /// No description provided for @aiCancelJob.
  ///
  /// In de, this message translates to:
  /// **'Auftrag abbrechen'**
  String get aiCancelJob;

  /// No description provided for @transcribe.
  ///
  /// In de, this message translates to:
  /// **'Transkribieren'**
  String get transcribe;

  /// No description provided for @transcribeQuestion.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{Die ausgewählte Aufnahme transkribieren und aufbereiten? Ein vorhandenes Transkript wird ersetzt, außer es wurde von einem Admin bearbeitet.} other{Die {count} ausgewählten Aufnahmen transkribieren und aufbereiten? Vorhandene Transkripte werden ersetzt, außer sie wurden von einem Admin bearbeitet.}}'**
  String transcribeQuestion(int count);

  /// No description provided for @transcribeStarted.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Aufnahme wird transkribiert} other{{count} Aufnahmen werden transkribiert}}'**
  String transcribeStarted(int count);

  /// No description provided for @similarRecords.
  ///
  /// In de, this message translates to:
  /// **'Ähnliche Aufnahmen'**
  String get similarRecords;

  /// No description provided for @noSimilarRecords.
  ///
  /// In de, this message translates to:
  /// **'Keine ähnlichen Aufnahmen gefunden'**
  String get noSimilarRecords;

  /// No description provided for @aiParallelProcessing.
  ///
  /// In de, this message translates to:
  /// **'Transkription und Aufbereitung parallel'**
  String get aiParallelProcessing;

  /// No description provided for @aiParallelProcessingInfo.
  ///
  /// In de, this message translates to:
  /// **'Nur einschalten, wenn Transkription und Chat-Modell nicht dieselbe GPU nutzen, sonst bremsen sie sich gegenseitig.'**
  String get aiParallelProcessingInfo;

  /// No description provided for @aiStagedProcessing.
  ///
  /// In de, this message translates to:
  /// **'Nach Stufen verarbeiten'**
  String get aiStagedProcessing;

  /// No description provided for @aiStagedProcessingInfo.
  ///
  /// In de, this message translates to:
  /// **'Transkribiert erst alle wartenden Aufnahmen und bereitet sie dann auf. Sinnvoll, wenn ein lokaler Server nicht alle Modelle gleichzeitig im Speicher halten kann.'**
  String get aiStagedProcessingInfo;

  /// No description provided for @excludeSelectionDescription.
  ///
  /// In de, this message translates to:
  /// **'Umkehren: Einträge zeigen, die keinem gewählten Wert entsprechen'**
  String get excludeSelectionDescription;

  /// No description provided for @excludedTag.
  ///
  /// In de, this message translates to:
  /// **'Nicht {label}'**
  String excludedTag(String label);

  /// No description provided for @roles.
  ///
  /// In de, this message translates to:
  /// **'Rollen'**
  String get roles;

  /// No description provided for @role.
  ///
  /// In de, this message translates to:
  /// **'Rolle'**
  String get role;

  /// No description provided for @fullAccess.
  ///
  /// In de, this message translates to:
  /// **'Vollzugriff'**
  String get fullAccess;

  /// No description provided for @fullAccessHint.
  ///
  /// In de, this message translates to:
  /// **'Erlaubt alles, auch Funktionen künftiger Versionen.'**
  String get fullAccessHint;

  /// No description provided for @permissionCount.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{Keine Berechtigungen} =1{1 Berechtigung} other{{count} Berechtigungen}}'**
  String permissionCount(int count);

  /// No description provided for @editRole.
  ///
  /// In de, this message translates to:
  /// **'Rolle bearbeiten'**
  String get editRole;

  /// No description provided for @createRole.
  ///
  /// In de, this message translates to:
  /// **'Rolle erstellen'**
  String get createRole;

  /// No description provided for @roleName.
  ///
  /// In de, this message translates to:
  /// **'Name der Rolle'**
  String get roleName;

  /// No description provided for @invalidRoleName.
  ///
  /// In de, this message translates to:
  /// **'Bitte einen Namen angeben.'**
  String get invalidRoleName;

  /// No description provided for @permissionAreaTranscripts.
  ///
  /// In de, this message translates to:
  /// **'Transkripte'**
  String get permissionAreaTranscripts;

  /// No description provided for @permissionAreaShareRules.
  ///
  /// In de, this message translates to:
  /// **'Freigaberegeln'**
  String get permissionAreaShareRules;

  /// No description provided for @permissionAreaFederationPeers.
  ///
  /// In de, this message translates to:
  /// **'Synchronisation – Instanzen'**
  String get permissionAreaFederationPeers;

  /// No description provided for @permissionAreaFederationInvitations.
  ///
  /// In de, this message translates to:
  /// **'Synchronisation – Einladungen'**
  String get permissionAreaFederationInvitations;

  /// No description provided for @permissionAreaFederationRules.
  ///
  /// In de, this message translates to:
  /// **'Synchronisation – Regeln'**
  String get permissionAreaFederationRules;

  /// No description provided for @permissionAreaFederationAudit.
  ///
  /// In de, this message translates to:
  /// **'Synchronisation – Protokoll'**
  String get permissionAreaFederationAudit;

  /// No description provided for @permissionAreaAiJobs.
  ///
  /// In de, this message translates to:
  /// **'KI – Aufträge'**
  String get permissionAreaAiJobs;

  /// No description provided for @permissionAreaAiTemplates.
  ///
  /// In de, this message translates to:
  /// **'KI – Vorlagen'**
  String get permissionAreaAiTemplates;

  /// No description provided for @permissionAreaAiGenres.
  ///
  /// In de, this message translates to:
  /// **'KI – Genres'**
  String get permissionAreaAiGenres;

  /// No description provided for @permissionAreaSettings.
  ///
  /// In de, this message translates to:
  /// **'Globale Einstellungen ändern'**
  String get permissionAreaSettings;

  /// No description provided for @permissionView.
  ///
  /// In de, this message translates to:
  /// **'Ansehen'**
  String get permissionView;

  /// No description provided for @permissionCreate.
  ///
  /// In de, this message translates to:
  /// **'Anlegen'**
  String get permissionCreate;

  /// No description provided for @permissionEdit.
  ///
  /// In de, this message translates to:
  /// **'Bearbeiten'**
  String get permissionEdit;

  /// No description provided for @permissionDelete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get permissionDelete;

  /// No description provided for @permissionUpload.
  ///
  /// In de, this message translates to:
  /// **'Hochladen'**
  String get permissionUpload;

  /// No description provided for @permissionAssignGroups.
  ///
  /// In de, this message translates to:
  /// **'Gruppen zuordnen'**
  String get permissionAssignGroups;

  /// No description provided for @permissionLock.
  ///
  /// In de, this message translates to:
  /// **'Sperren'**
  String get permissionLock;

  /// No description provided for @permissionSync.
  ///
  /// In de, this message translates to:
  /// **'Synchronisieren'**
  String get permissionSync;

  /// No description provided for @permissionExport.
  ///
  /// In de, this message translates to:
  /// **'Exportieren'**
  String get permissionExport;

  /// No description provided for @permissionRegister.
  ///
  /// In de, this message translates to:
  /// **'Registrieren'**
  String get permissionRegister;

  /// No description provided for @permissionStatistics.
  ///
  /// In de, this message translates to:
  /// **'Statistiken ansehen'**
  String get permissionStatistics;

  /// No description provided for @permissionControl.
  ///
  /// In de, this message translates to:
  /// **'Starten und stoppen'**
  String get permissionControl;

  /// No description provided for @permissionCredentials.
  ///
  /// In de, this message translates to:
  /// **'Zugangsdaten verwalten'**
  String get permissionCredentials;

  /// No description provided for @permissionApprove.
  ///
  /// In de, this message translates to:
  /// **'Anfragen bestätigen oder ablehnen'**
  String get permissionApprove;

  /// No description provided for @permissionUnlink.
  ///
  /// In de, this message translates to:
  /// **'Verbindung trennen'**
  String get permissionUnlink;

  /// No description provided for @permissionAddress.
  ///
  /// In de, this message translates to:
  /// **'Adresse ändern'**
  String get permissionAddress;

  /// No description provided for @permissionStart.
  ///
  /// In de, this message translates to:
  /// **'Starten'**
  String get permissionStart;

  /// No description provided for @permissionCancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get permissionCancel;

  /// No description provided for @permissionReprocess.
  ///
  /// In de, this message translates to:
  /// **'Neu verarbeiten'**
  String get permissionReprocess;

  /// No description provided for @permissionAssignRoles.
  ///
  /// In de, this message translates to:
  /// **'Rollen zuordnen'**
  String get permissionAssignRoles;

  /// No description provided for @permissionSettingsCompression.
  ///
  /// In de, this message translates to:
  /// **'Komprimierung'**
  String get permissionSettingsCompression;

  /// No description provided for @permissionSettingsAi.
  ///
  /// In de, this message translates to:
  /// **'KI'**
  String get permissionSettingsAi;

  /// No description provided for @permissionSettingsStorage.
  ///
  /// In de, this message translates to:
  /// **'Speicher'**
  String get permissionSettingsStorage;

  /// No description provided for @errorSelfDelete.
  ///
  /// In de, this message translates to:
  /// **'Das eigene Konto kann nicht gelöscht werden.'**
  String get errorSelfDelete;

  /// No description provided for @errorOwnRoles.
  ///
  /// In de, this message translates to:
  /// **'Die eigenen Rollen kann nur ein anderer Admin ändern.'**
  String get errorOwnRoles;

  /// No description provided for @errorLastSuperadmin.
  ///
  /// In de, this message translates to:
  /// **'Es muss immer mindestens einen Superadmin geben.'**
  String get errorLastSuperadmin;

  /// No description provided for @errorSuperadminRequired.
  ///
  /// In de, this message translates to:
  /// **'Nur ein Superadmin darf Vollzugriff vergeben oder Admins und Rollen mit Vollzugriff ändern.'**
  String get errorSuperadminRequired;

  /// No description provided for @errorRoleProtected.
  ///
  /// In de, this message translates to:
  /// **'Die Superadmin-Rolle kann weder geändert noch gelöscht werden.'**
  String get errorRoleProtected;

  /// No description provided for @resetPassword.
  ///
  /// In de, this message translates to:
  /// **'Passwort zurücksetzen'**
  String get resetPassword;

  /// No description provided for @resetPasswordQuestion.
  ///
  /// In de, this message translates to:
  /// **'Passwort zurücksetzen?'**
  String get resetPasswordQuestion;

  /// No description provided for @resetPasswordInfo.
  ///
  /// In de, this message translates to:
  /// **'Das bisherige Passwort gilt dann nicht mehr und der Admin wird auf allen Geräten abgemeldet. Für die nächste Anmeldung wird ein Einmalpasswort erstellt.'**
  String get resetPasswordInfo;

  /// No description provided for @resetPasswordAction.
  ///
  /// In de, this message translates to:
  /// **'Zurücksetzen'**
  String get resetPasswordAction;

  /// No description provided for @oneTimePassword.
  ///
  /// In de, this message translates to:
  /// **'Einmalpasswort'**
  String get oneTimePassword;

  /// No description provided for @oneTimePasswordInfo.
  ///
  /// In de, this message translates to:
  /// **'Gib das Passwort an den Admin weiter. Es wird nach dem Schließen nicht mehr angezeigt und muss bei der nächsten Anmeldung geändert werden.'**
  String get oneTimePasswordInfo;

  /// No description provided for @errorOwnPassword.
  ///
  /// In de, this message translates to:
  /// **'Das eigene Passwort kann nur mit dem aktuellen Passwort geändert werden.'**
  String get errorOwnPassword;

  /// No description provided for @errorMorePermissions.
  ///
  /// In de, this message translates to:
  /// **'Der Admin hat Rechte, die dir fehlen. Sein Passwort kann nur ein Admin mit denselben Rechten zurücksetzen.'**
  String get errorMorePermissions;

  /// No description provided for @errorMissingPermissions.
  ///
  /// In de, this message translates to:
  /// **'Die Rolle enthält Rechte, die dir fehlen. Du kannst nur Rechte vergeben, die du selbst hast.'**
  String get errorMissingPermissions;

  /// No description provided for @permissionRequires.
  ///
  /// In de, this message translates to:
  /// **'Benötigt: {permissions}'**
  String permissionRequires(String permissions);

  /// No description provided for @rolesNotAssigned.
  ///
  /// In de, this message translates to:
  /// **'Die Rollen von {names} wurden nicht geändert, weil du sie nicht ändern darfst.'**
  String rolesNotAssigned(String names);

  /// No description provided for @livestreamFullscreen.
  ///
  /// In de, this message translates to:
  /// **'Vollbild'**
  String get livestreamFullscreen;

  /// No description provided for @livestreamFullscreenExit.
  ///
  /// In de, this message translates to:
  /// **'Vollbild verlassen'**
  String get livestreamFullscreenExit;

  /// No description provided for @shareStepOptions.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get shareStepOptions;

  /// No description provided for @shareStepLink.
  ///
  /// In de, this message translates to:
  /// **'Link'**
  String get shareStepLink;

  /// No description provided for @livestreamPlay.
  ///
  /// In de, this message translates to:
  /// **'Abspielen'**
  String get livestreamPlay;

  /// No description provided for @livestreamPause.
  ///
  /// In de, this message translates to:
  /// **'Pausieren'**
  String get livestreamPause;

  /// No description provided for @playOutcome.
  ///
  /// In de, this message translates to:
  /// **'Ausgang der Wiedergaben'**
  String get playOutcome;

  /// No description provided for @playOutcomeHint.
  ///
  /// In de, this message translates to:
  /// **'Wie die Wiedergaben im Zeitraum endeten.'**
  String get playOutcomeHint;

  /// No description provided for @playCompleted.
  ///
  /// In de, this message translates to:
  /// **'Bis zum Ende'**
  String get playCompleted;

  /// No description provided for @playSkipped.
  ///
  /// In de, this message translates to:
  /// **'Übersprungen'**
  String get playSkipped;

  /// No description provided for @playAborted.
  ///
  /// In de, this message translates to:
  /// **'Abgebrochen'**
  String get playAborted;

  /// No description provided for @clientsPlatforms.
  ///
  /// In de, this message translates to:
  /// **'Geräte nach System'**
  String get clientsPlatforms;

  /// No description provided for @clientsPlatformsHint.
  ///
  /// In de, this message translates to:
  /// **'Alle registrierten Geräte, unabhängig vom Zeitraum.'**
  String get clientsPlatformsHint;

  /// No description provided for @platformIos.
  ///
  /// In de, this message translates to:
  /// **'iOS'**
  String get platformIos;

  /// No description provided for @platformAndroid.
  ///
  /// In de, this message translates to:
  /// **'Android'**
  String get platformAndroid;

  /// No description provided for @kpiDiscoveredNote.
  ///
  /// In de, this message translates to:
  /// **'der gehörten Aufnahmen'**
  String get kpiDiscoveredNote;

  /// No description provided for @trendNew.
  ///
  /// In de, this message translates to:
  /// **'neu'**
  String get trendNew;

  /// No description provided for @unplayedHint.
  ///
  /// In de, this message translates to:
  /// **'Ohne gemeldete Wiedergabe. Geräte, die ihre Hörstatistik nicht teilen, können sie trotzdem gehört haben.'**
  String get unplayedHint;

  /// No description provided for @statisticsShared.
  ///
  /// In de, this message translates to:
  /// **'Wiedergaben, Hördauer und Ranglisten stammen nur von Geräten, die ihre Hörstatistik teilen (zurzeit {share}). Sie stehen deshalb als Anteile da, 100 % ist der höchste Wert. Die Hörer zählt der Server vollständig.'**
  String statisticsShared(String share);

  /// No description provided for @statisticsSharedUnknown.
  ///
  /// In de, this message translates to:
  /// **'Wiedergaben, Hördauer und Ranglisten stammen nur von Geräten, die ihre Hörstatistik teilen. Sie stehen deshalb als Anteile da, 100 % ist der höchste Wert. Die Hörer zählt der Server vollständig.'**
  String get statisticsSharedUnknown;

  /// No description provided for @aiSuggestTitle.
  ///
  /// In de, this message translates to:
  /// **'Titel von der KI ermitteln'**
  String get aiSuggestTitle;

  /// No description provided for @aiSuggestingTitle.
  ///
  /// In de, this message translates to:
  /// **'KI ermittelt den Titel …'**
  String get aiSuggestingTitle;

  /// No description provided for @aiSuggestLanguage.
  ///
  /// In de, this message translates to:
  /// **'Sprache von der KI ermitteln'**
  String get aiSuggestLanguage;

  /// No description provided for @aiSuggestingLanguage.
  ///
  /// In de, this message translates to:
  /// **'KI ermittelt die Sprache …'**
  String get aiSuggestingLanguage;

  /// No description provided for @aiNoTitleFound.
  ///
  /// In de, this message translates to:
  /// **'Die KI konnte keinen Titel ermitteln'**
  String get aiNoTitleFound;

  /// No description provided for @aiNoLanguageFound.
  ///
  /// In de, this message translates to:
  /// **'Die KI konnte die Sprache nicht ermitteln'**
  String get aiNoLanguageFound;

  /// No description provided for @aiSuggestionFailed.
  ///
  /// In de, this message translates to:
  /// **'Die KI hat nicht geantwortet: {message}'**
  String aiSuggestionFailed(String message);

  /// No description provided for @aiModelsFailed.
  ///
  /// In de, this message translates to:
  /// **'Modelle konnten nicht geladen werden: {message}'**
  String aiModelsFailed(String message);

  /// No description provided for @aiTitleMode.
  ///
  /// In de, this message translates to:
  /// **'Titel aus'**
  String get aiTitleMode;

  /// No description provided for @aiTitleModeBeginning.
  ///
  /// In de, this message translates to:
  /// **'Anfang des Textes'**
  String get aiTitleModeBeginning;

  /// No description provided for @aiTitleModeBeginningInfo.
  ///
  /// In de, this message translates to:
  /// **'Die ersten Wörter ohne Satzzeichen, höchstens 7, z. B. für Lieder und Gedichte'**
  String get aiTitleModeBeginningInfo;

  /// No description provided for @aiTitleModeContent.
  ///
  /// In de, this message translates to:
  /// **'Inhalt'**
  String get aiTitleModeContent;

  /// No description provided for @aiTitleModeContentInfo.
  ///
  /// In de, this message translates to:
  /// **'Das Sprachmodell benennt das Thema, z. B. für Reden'**
  String get aiTitleModeContentInfo;

  /// No description provided for @transcriptProcessing.
  ///
  /// In de, this message translates to:
  /// **'Die Aufnahme wird gerade verarbeitet'**
  String get transcriptProcessing;

  /// No description provided for @transcriptChangesKept.
  ///
  /// In de, this message translates to:
  /// **'Die Aufnahme wurde neu verarbeitet. Ihre ungespeicherten Änderungen am Transkript bleiben erhalten.'**
  String get transcriptChangesKept;

  /// No description provided for @catalog.
  ///
  /// In de, this message translates to:
  /// **'Katalog'**
  String get catalog;

  /// No description provided for @covers.
  ///
  /// In de, this message translates to:
  /// **'Cover'**
  String get covers;

  /// No description provided for @trackNumber.
  ///
  /// In de, this message translates to:
  /// **'Tracknummer'**
  String get trackNumber;

  /// No description provided for @invalidTrackNumber.
  ///
  /// In de, this message translates to:
  /// **'Bitte eine Zahl von 0 bis 2147483647 eingeben.'**
  String get invalidTrackNumber;

  /// No description provided for @usageRecords.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Aufnahme} other{{count} Aufnahmen}}'**
  String usageRecords(int count);

  /// No description provided for @usageShareRules.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Freigaberegel} other{{count} Freigaberegeln}}'**
  String usageShareRules(int count);

  /// No description provided for @usageSyncRules.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Synchronisationsregel} other{{count} Synchronisationsregeln}}'**
  String usageSyncRules(int count);

  /// No description provided for @usageCovers.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Standardcover} other{{count} Standardcover}}'**
  String usageCovers(int count);

  /// No description provided for @usageAi.
  ///
  /// In de, this message translates to:
  /// **'1 KI-Einstellung'**
  String get usageAi;

  /// No description provided for @usageBitrate.
  ///
  /// In de, this message translates to:
  /// **'1 Bitrate'**
  String get usageBitrate;

  /// No description provided for @usageValidation.
  ///
  /// In de, this message translates to:
  /// **'1 MP3-Tag Validierung'**
  String get usageValidation;

  /// No description provided for @usageDefault.
  ///
  /// In de, this message translates to:
  /// **'Standard für {values}'**
  String usageDefault(String values);

  /// No description provided for @usageGenres.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Genre} other{{count} Genres}}'**
  String usageGenres(int count);

  /// No description provided for @usageArtists.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Interpret} other{{count} Interpreten}}'**
  String usageArtists(int count);

  /// No description provided for @usageAlbums.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Album} other{{count} Alben}}'**
  String usageAlbums(int count);

  /// No description provided for @stillUsed.
  ///
  /// In de, this message translates to:
  /// **'Löschen nicht möglich, noch zugeordnet: {usage}'**
  String stillUsed(String usage);

  /// No description provided for @usage.
  ///
  /// In de, this message translates to:
  /// **'Verwendung'**
  String get usage;

  /// No description provided for @usageHidden.
  ///
  /// In de, this message translates to:
  /// **'Für diese Zuordnungen fehlt Ihnen die Berechtigung. Sie werden daher nicht einzeln angezeigt.'**
  String get usageHidden;

  /// No description provided for @libraryName.
  ///
  /// In de, this message translates to:
  /// **'Bezeichnung'**
  String get libraryName;

  /// No description provided for @invalidLibraryName.
  ///
  /// In de, this message translates to:
  /// **'Eine Bezeichnung muss angegeben werden.'**
  String get invalidLibraryName;

  /// No description provided for @createGenre.
  ///
  /// In de, this message translates to:
  /// **'Genre erstellen'**
  String get createGenre;

  /// No description provided for @createArtist.
  ///
  /// In de, this message translates to:
  /// **'Interpret erstellen'**
  String get createArtist;

  /// No description provided for @createAlbum.
  ///
  /// In de, this message translates to:
  /// **'Album erstellen'**
  String get createAlbum;

  /// No description provided for @libraryNameExists.
  ///
  /// In de, this message translates to:
  /// **'Diese Bezeichnung gibt es bereits.'**
  String get libraryNameExists;

  /// No description provided for @editGenre.
  ///
  /// In de, this message translates to:
  /// **'Genre bearbeiten'**
  String get editGenre;

  /// No description provided for @editArtist.
  ///
  /// In de, this message translates to:
  /// **'Interpret bearbeiten'**
  String get editArtist;

  /// No description provided for @editAlbum.
  ///
  /// In de, this message translates to:
  /// **'Album bearbeiten'**
  String get editAlbum;

  /// No description provided for @editCover.
  ///
  /// In de, this message translates to:
  /// **'Cover bearbeiten'**
  String get editCover;

  /// No description provided for @createCover.
  ///
  /// In de, this message translates to:
  /// **'Cover erstellen'**
  String get createCover;

  /// No description provided for @merge.
  ///
  /// In de, this message translates to:
  /// **'Zusammenführen'**
  String get merge;

  /// No description provided for @mergeQuestion.
  ///
  /// In de, this message translates to:
  /// **'Mit „{name}“ zusammenführen?'**
  String mergeQuestion(String name);

  /// No description provided for @mergeMessage.
  ///
  /// In de, this message translates to:
  /// **'„{target}“ gibt es bereits. Alle Zuordnungen von „{source}“ werden auf „{target}“ umgestellt ({usage}). „{source}“ wird danach gelöscht. Das kann nicht rückgängig gemacht werden.'**
  String mergeMessage(String source, String target, String usage);

  /// No description provided for @mergeRulesHint.
  ///
  /// In de, this message translates to:
  /// **'Regeln für „{source}“ gelten danach für alle Aufnahmen von „{target}“. Dadurch können mehr Aufnahmen geteilt oder übertragen werden.'**
  String mergeRulesHint(String source, String target);

  /// No description provided for @coverExists.
  ///
  /// In de, this message translates to:
  /// **'Dieses Bild ist bereits in der Bibliothek.'**
  String get coverExists;

  /// No description provided for @mergeCoverQuestion.
  ///
  /// In de, this message translates to:
  /// **'Cover zusammenführen?'**
  String get mergeCoverQuestion;

  /// No description provided for @mergeCoverMessage.
  ///
  /// In de, this message translates to:
  /// **'Dieses Bild gibt es bereits in der Bibliothek. Alle Zuordnungen dieses Covers werden darauf umgestellt ({usage}), danach wird dieses Cover gelöscht. Andere Änderungen im Formular gehen verloren. Das kann nicht rückgängig gemacht werden.'**
  String mergeCoverMessage(String usage);

  /// No description provided for @coverFromLibrary.
  ///
  /// In de, this message translates to:
  /// **'Aus Bibliothek wählen'**
  String get coverFromLibrary;

  /// No description provided for @selectCover.
  ///
  /// In de, this message translates to:
  /// **'Cover wählen'**
  String get selectCover;

  /// No description provided for @uploadImage.
  ///
  /// In de, this message translates to:
  /// **'Bild hochladen'**
  String get uploadImage;

  /// No description provided for @invalidCoverMissing.
  ///
  /// In de, this message translates to:
  /// **'Bitte ein Bild wählen.'**
  String get invalidCoverMissing;

  /// No description provided for @coverDefaultInfo.
  ///
  /// In de, this message translates to:
  /// **'Wird beim Hochladen zugeordnet, wenn die Aufnahme kein Cover hat. Genre, Interpret und Album müssen passen, eine leere Auswahl passt immer.'**
  String get coverDefaultInfo;

  /// No description provided for @coverWithoutName.
  ///
  /// In de, this message translates to:
  /// **'Ohne Bezeichnung'**
  String get coverWithoutName;

  /// No description provided for @coverDrop.
  ///
  /// In de, this message translates to:
  /// **'Bilder hier ablegen, um sie hochzuladen'**
  String get coverDrop;

  /// No description provided for @coversUploaded.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Cover hochgeladen} other{{count} Cover hochgeladen}}'**
  String coversUploaded(int count);

  /// No description provided for @coversSkipped.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Bild war schon vorhanden oder ungültig} other{{count} Bilder waren schon vorhanden oder ungültig}}'**
  String coversSkipped(int count);

  /// No description provided for @aiImageInfo.
  ///
  /// In de, this message translates to:
  /// **'Erstellt Cover aus einer Beschreibung. Ohne Bild-API wird die Funktion nicht angeboten.'**
  String get aiImageInfo;

  /// No description provided for @download.
  ///
  /// In de, this message translates to:
  /// **'Herunterladen'**
  String get download;

  /// No description provided for @coversDownloaded.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Cover gespeichert} other{{count} Cover gespeichert}}'**
  String coversDownloaded(int count);

  /// No description provided for @coverAi.
  ///
  /// In de, this message translates to:
  /// **'Mit KI entwerfen'**
  String get coverAi;

  /// No description provided for @coverAiDescription.
  ///
  /// In de, this message translates to:
  /// **'Beschreibung'**
  String get coverAiDescription;

  /// No description provided for @coverAiInfo.
  ///
  /// In de, this message translates to:
  /// **'Die KI erstellt das Cover nach Ihrer Beschreibung. Es wird erst mit „Übernehmen“ verwendet.'**
  String get coverAiInfo;

  /// No description provided for @coverAiCreate.
  ///
  /// In de, this message translates to:
  /// **'Entwerfen'**
  String get coverAiCreate;

  /// No description provided for @coverAiBusy.
  ///
  /// In de, this message translates to:
  /// **'Cover wird erstellt'**
  String get coverAiBusy;

  /// No description provided for @coverAiApply.
  ///
  /// In de, this message translates to:
  /// **'Übernehmen'**
  String get coverAiApply;

  /// No description provided for @invalidFilenameFormat.
  ///
  /// In de, this message translates to:
  /// **'Das Format ist kein gültiger regulärer Ausdruck.'**
  String get invalidFilenameFormat;

  /// No description provided for @selectedStillUsed.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{Löschen nicht möglich: 1 gewählter Eintrag ist noch zugeordnet} other{Löschen nicht möglich: {count} gewählte Einträge sind noch zugeordnet}}'**
  String selectedStillUsed(int count);

  /// No description provided for @tagUpload.
  ///
  /// In de, this message translates to:
  /// **'Rohdateien hochladen'**
  String get tagUpload;

  /// No description provided for @tagUploadInfo.
  ///
  /// In de, this message translates to:
  /// **'Aufnahmen ohne Tags aus einem Ordner nacheinander ausfüllen und hochladen.'**
  String get tagUploadInfo;

  /// No description provided for @uploadFilesInfo.
  ///
  /// In de, this message translates to:
  /// **'Dateien hochladen, die schon Tags haben.'**
  String get uploadFilesInfo;

  /// No description provided for @uploadFolderInfo.
  ///
  /// In de, this message translates to:
  /// **'Alle Audiodateien eines Ordners und seiner Unterordner hochladen.'**
  String get uploadFolderInfo;

  /// No description provided for @uploadFormats.
  ///
  /// In de, this message translates to:
  /// **'Formate: {formats}'**
  String uploadFormats(String formats);

  /// No description provided for @uploadBack.
  ///
  /// In de, this message translates to:
  /// **'Zurück zu den Uploads'**
  String get uploadBack;

  /// No description provided for @uploadFileExists.
  ///
  /// In de, this message translates to:
  /// **'Datei ist bereits in der Bibliothek vorhanden.'**
  String get uploadFileExists;

  /// No description provided for @taggingNew.
  ///
  /// In de, this message translates to:
  /// **'Neue Sitzung'**
  String get taggingNew;

  /// No description provided for @taggingSource.
  ///
  /// In de, this message translates to:
  /// **'Quellverzeichnis'**
  String get taggingSource;

  /// No description provided for @taggingSourceMissing.
  ///
  /// In de, this message translates to:
  /// **'Bitte ein Verzeichnis auswählen.'**
  String get taggingSourceMissing;

  /// No description provided for @taggingChooseSource.
  ///
  /// In de, this message translates to:
  /// **'Verzeichnis auswählen'**
  String get taggingChooseSource;

  /// No description provided for @taggingDate.
  ///
  /// In de, this message translates to:
  /// **'Datum der Aufnahmen'**
  String get taggingDate;

  /// No description provided for @taggingDateFile.
  ///
  /// In de, this message translates to:
  /// **'Dateidatum'**
  String get taggingDateFile;

  /// No description provided for @taggingDateSession.
  ///
  /// In de, this message translates to:
  /// **'Datum der Sitzung'**
  String get taggingDateSession;

  /// No description provided for @taggingStart.
  ///
  /// In de, this message translates to:
  /// **'Starten'**
  String get taggingStart;

  /// No description provided for @taggingOpen.
  ///
  /// In de, this message translates to:
  /// **'Offen'**
  String get taggingOpen;

  /// No description provided for @taggingProgress.
  ///
  /// In de, this message translates to:
  /// **'{done} von {total} bearbeitet'**
  String taggingProgress(int done, int total);

  /// No description provided for @taggingStateOpen.
  ///
  /// In de, this message translates to:
  /// **'Offen'**
  String get taggingStateOpen;

  /// No description provided for @taggingStateDone.
  ///
  /// In de, this message translates to:
  /// **'Bearbeitet'**
  String get taggingStateDone;

  /// No description provided for @taggingNoSession.
  ///
  /// In de, this message translates to:
  /// **'Wähle ein Verzeichnis mit Rohdateien, um sie zu taggen und hochzuladen.'**
  String get taggingNoSession;

  /// No description provided for @taggingFolderFailed.
  ///
  /// In de, this message translates to:
  /// **'Das Verzeichnis kann nicht gelesen werden: {folder}'**
  String taggingFolderFailed(String folder);

  /// No description provided for @taggingFinished.
  ///
  /// In de, this message translates to:
  /// **'Alle Dateien sind bearbeitet.'**
  String get taggingFinished;

  /// No description provided for @taggingFileChanged.
  ///
  /// In de, this message translates to:
  /// **'Die Datei hat sich geändert oder fehlt. Ist die Aufnahme beendet, bitte erneut speichern.'**
  String get taggingFileChanged;

  /// No description provided for @taggingKeep.
  ///
  /// In de, this message translates to:
  /// **'Für die Sitzung übernehmen'**
  String get taggingKeep;

  /// No description provided for @taggingKept.
  ///
  /// In de, this message translates to:
  /// **'Gilt für die Sitzung'**
  String get taggingKept;

  /// No description provided for @taggingTitleAi.
  ///
  /// In de, this message translates to:
  /// **'Ohne Titel wird er nach dem Hochladen automatisch im Hintergrund erzeugt.'**
  String get taggingTitleAi;

  /// No description provided for @taggingTitleFile.
  ///
  /// In de, this message translates to:
  /// **'Ohne Titel wird der Dateiname verwendet.'**
  String get taggingTitleFile;

  /// No description provided for @taggingCoverAuto.
  ///
  /// In de, this message translates to:
  /// **'Aus der Bibliothek'**
  String get taggingCoverAuto;

  /// No description provided for @taggingTrackMissing.
  ///
  /// In de, this message translates to:
  /// **'Bitte eine Zahl ab 1 eingeben.'**
  String get taggingTrackMissing;

  /// No description provided for @taggingReopen.
  ///
  /// In de, this message translates to:
  /// **'Als offen markieren'**
  String get taggingReopen;

  /// No description provided for @taggingReopenHint.
  ///
  /// In de, this message translates to:
  /// **'Datei ist bearbeitet. Zum erneuten Hochladen im Menü „Als offen markieren“ wählen.'**
  String get taggingReopenHint;

  /// No description provided for @backup.
  ///
  /// In de, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @backupFolder.
  ///
  /// In de, this message translates to:
  /// **'Backupverzeichnis'**
  String get backupFolder;

  /// No description provided for @backupStateNotConfigured.
  ///
  /// In de, this message translates to:
  /// **'Auf dem Server ist kein Backupverzeichnis eingebunden (BACKUP_PATH).'**
  String get backupStateNotConfigured;

  /// No description provided for @backupStateNotConnected.
  ///
  /// In de, this message translates to:
  /// **'Verzeichnis gefunden, aber noch nicht verbunden.'**
  String get backupStateNotConnected;

  /// No description provided for @backupStateConnected.
  ///
  /// In de, this message translates to:
  /// **'Verbunden'**
  String get backupStateConnected;

  /// No description provided for @backupStateUnreachable.
  ///
  /// In de, this message translates to:
  /// **'Das Verzeichnis antwortet nicht. Aufnahmen werden nachgeholt, sobald es wieder da ist.'**
  String get backupStateUnreachable;

  /// No description provided for @backupStateOtherFolder.
  ///
  /// In de, this message translates to:
  /// **'Das Netzlaufwerk ist auf dem Server nicht eingehängt oder es ist ein anderes Laufwerk. Es wird nichts gesichert.'**
  String get backupStateOtherFolder;

  /// No description provided for @backupStateAccessDenied.
  ///
  /// In de, this message translates to:
  /// **'Der Server darf im Verzeichnis nicht schreiben. Bitte die Rechte des Verzeichnisses prüfen.'**
  String get backupStateAccessDenied;

  /// No description provided for @backupStateDiskFull.
  ///
  /// In de, this message translates to:
  /// **'Im Verzeichnis ist kein Platz mehr.'**
  String get backupStateDiskFull;

  /// No description provided for @backupConnect.
  ///
  /// In de, this message translates to:
  /// **'Verbinden'**
  String get backupConnect;

  /// No description provided for @backupCheck.
  ///
  /// In de, this message translates to:
  /// **'Prüfen'**
  String get backupCheck;

  /// No description provided for @backupReplaceTitle.
  ///
  /// In de, this message translates to:
  /// **'Anderes Laufwerk verbinden?'**
  String get backupReplaceTitle;

  /// No description provided for @backupReplaceInfo.
  ///
  /// In de, this message translates to:
  /// **'Fortfahren, wenn du das Laufwerk absichtlich gewechselt hast. Ist nur die NAS nicht eingehängt, würden die Aufnahmen auf dem Server statt auf der NAS landen.'**
  String get backupReplaceInfo;

  /// No description provided for @backupNames.
  ///
  /// In de, this message translates to:
  /// **'Ordner und Dateinamen'**
  String get backupNames;

  /// No description provided for @backupNamesInfo.
  ///
  /// In de, this message translates to:
  /// **'Regel, nach der neue Dateien abgelegt werden'**
  String get backupNamesInfo;

  /// No description provided for @backupPreview.
  ///
  /// In de, this message translates to:
  /// **'Vorschau'**
  String get backupPreview;

  /// No description provided for @backupUseTemplate.
  ///
  /// In de, this message translates to:
  /// **'Vorlage verwenden'**
  String get backupUseTemplate;

  /// No description provided for @backupTemplateDay.
  ///
  /// In de, this message translates to:
  /// **'Ein Ordner je Tag'**
  String get backupTemplateDay;

  /// No description provided for @backupTemplateSessions.
  ///
  /// In de, this message translates to:
  /// **'Unterordner je Sitzung'**
  String get backupTemplateSessions;

  /// No description provided for @backupTemplateSession.
  ///
  /// In de, this message translates to:
  /// **'Ordner je Sitzung'**
  String get backupTemplateSession;

  /// No description provided for @backupTemplateSpaces.
  ///
  /// In de, this message translates to:
  /// **'Vierstelliges Jahr mit Leerzeichen'**
  String get backupTemplateSpaces;

  /// No description provided for @backupFolders.
  ///
  /// In de, this message translates to:
  /// **'Ordner'**
  String get backupFolders;

  /// No description provided for @backupFolderLevel.
  ///
  /// In de, this message translates to:
  /// **'Ordner {level}'**
  String backupFolderLevel(int level);

  /// No description provided for @backupAddLevel.
  ///
  /// In de, this message translates to:
  /// **'Ebene hinzufügen'**
  String get backupAddLevel;

  /// No description provided for @backupRemoveLevel.
  ///
  /// In de, this message translates to:
  /// **'Ebene löschen'**
  String get backupRemoveLevel;

  /// No description provided for @backupFileName.
  ///
  /// In de, this message translates to:
  /// **'Dateiname'**
  String get backupFileName;

  /// No description provided for @backupAddPart.
  ///
  /// In de, this message translates to:
  /// **'Baustein hinzufügen'**
  String get backupAddPart;

  /// No description provided for @backupPartMissing.
  ///
  /// In de, this message translates to:
  /// **'Bitte mindestens einen Baustein hinzufügen.'**
  String get backupPartMissing;

  /// No description provided for @backupMovePartBack.
  ///
  /// In de, this message translates to:
  /// **'Nach links verschieben'**
  String get backupMovePartBack;

  /// No description provided for @backupMovePartForward.
  ///
  /// In de, this message translates to:
  /// **'Nach rechts verschieben'**
  String get backupMovePartForward;

  /// No description provided for @backupSimilarNames.
  ///
  /// In de, this message translates to:
  /// **'Aufnahmen eines Tages bekommen so leicht denselben Namen. Weitere erhalten eine Nummer, z. B. (2).'**
  String get backupSimilarNames;

  /// No description provided for @backupNamesLanguage.
  ///
  /// In de, this message translates to:
  /// **'Sprache der Monate und Wochentage'**
  String get backupNamesLanguage;

  /// No description provided for @backupPartText.
  ///
  /// In de, this message translates to:
  /// **'Text'**
  String get backupPartText;

  /// No description provided for @backupPartYear.
  ///
  /// In de, this message translates to:
  /// **'Jahr'**
  String get backupPartYear;

  /// No description provided for @backupPartMonth.
  ///
  /// In de, this message translates to:
  /// **'Monat'**
  String get backupPartMonth;

  /// No description provided for @backupPartDay.
  ///
  /// In de, this message translates to:
  /// **'Tag'**
  String get backupPartDay;

  /// No description provided for @backupPartWeekday.
  ///
  /// In de, this message translates to:
  /// **'Wochentag'**
  String get backupPartWeekday;

  /// No description provided for @backupSession.
  ///
  /// In de, this message translates to:
  /// **'Sitzung'**
  String get backupSession;

  /// No description provided for @backupSessionName.
  ///
  /// In de, this message translates to:
  /// **'Name der Sitzung'**
  String get backupSessionName;

  /// No description provided for @backupPartFileName.
  ///
  /// In de, this message translates to:
  /// **'Ursprünglicher Dateiname'**
  String get backupPartFileName;

  /// No description provided for @backupFormat.
  ///
  /// In de, this message translates to:
  /// **'Format'**
  String get backupFormat;

  /// No description provided for @backupLetterCase.
  ///
  /// In de, this message translates to:
  /// **'Schreibweise'**
  String get backupLetterCase;

  /// No description provided for @backupCaseOriginal.
  ///
  /// In de, this message translates to:
  /// **'Wie eingegeben'**
  String get backupCaseOriginal;

  /// No description provided for @backupCaseUpper.
  ///
  /// In de, this message translates to:
  /// **'Großbuchstaben'**
  String get backupCaseUpper;

  /// No description provided for @backupCaseLower.
  ///
  /// In de, this message translates to:
  /// **'Kleinbuchstaben'**
  String get backupCaseLower;

  /// No description provided for @backupSpaces.
  ///
  /// In de, this message translates to:
  /// **'Leerzeichen'**
  String get backupSpaces;

  /// No description provided for @backupSpacesKeep.
  ///
  /// In de, this message translates to:
  /// **'Beibehalten'**
  String get backupSpacesKeep;

  /// No description provided for @backupSpacesRemove.
  ///
  /// In de, this message translates to:
  /// **'Entfernen'**
  String get backupSpacesRemove;

  /// No description provided for @backupSpacesReplace.
  ///
  /// In de, this message translates to:
  /// **'Ersetzen durch {text}'**
  String backupSpacesReplace(String text);

  /// No description provided for @backupFallback.
  ///
  /// In de, this message translates to:
  /// **'Wenn leer'**
  String get backupFallback;

  /// No description provided for @backupFallbackInfo.
  ///
  /// In de, this message translates to:
  /// **'Ohne Eingabe entfällt der Baustein.'**
  String get backupFallbackInfo;

  /// No description provided for @backupInvalidChars.
  ///
  /// In de, this message translates to:
  /// **'In Dateinamen nicht erlaubt: / \\ : * ? \" < > |'**
  String get backupInvalidChars;

  /// No description provided for @backupTextMissing.
  ///
  /// In de, this message translates to:
  /// **'Bitte einen Text eingeben, auch ein Leerzeichen ist möglich.'**
  String get backupTextMissing;

  /// No description provided for @backupUpload.
  ///
  /// In de, this message translates to:
  /// **'Im Backup sichern'**
  String get backupUpload;

  /// No description provided for @backupUploadInfo.
  ///
  /// In de, this message translates to:
  /// **'Als MP3 mit Tags. Die Quelldatei bleibt unverändert.'**
  String get backupUploadInfo;

  /// No description provided for @backupStateSaved.
  ///
  /// In de, this message translates to:
  /// **'Gesichert'**
  String get backupStateSaved;

  /// No description provided for @backupStateWaiting.
  ///
  /// In de, this message translates to:
  /// **'Wartet'**
  String get backupStateWaiting;

  /// No description provided for @backupStateProblem.
  ///
  /// In de, this message translates to:
  /// **'Problem'**
  String get backupStateProblem;

  /// No description provided for @backupStateNone.
  ///
  /// In de, this message translates to:
  /// **'Nicht gesichert'**
  String get backupStateNone;

  /// No description provided for @backupSavedAt.
  ///
  /// In de, this message translates to:
  /// **'Gesichert am {date}'**
  String backupSavedAt(String date);

  /// No description provided for @backupWaitingInfo.
  ///
  /// In de, this message translates to:
  /// **'Wird in Kürze gesichert.'**
  String get backupWaitingInfo;

  /// No description provided for @backupRetryAt.
  ///
  /// In de, this message translates to:
  /// **'{reason} Nächster Versuch: {date}'**
  String backupRetryAt(String reason, String date);

  /// No description provided for @backupFileChanged.
  ///
  /// In de, this message translates to:
  /// **'Die Datei wurde außerhalb von MML geändert und wird nicht mehr aktualisiert.'**
  String get backupFileChanged;

  /// No description provided for @backupFileMissing.
  ///
  /// In de, this message translates to:
  /// **'Die Datei wurde im Backup gelöscht oder verschoben.'**
  String get backupFileMissing;

  /// No description provided for @backupErrorSource.
  ///
  /// In de, this message translates to:
  /// **'Die Audiodatei fehlt in der Bibliothek.'**
  String get backupErrorSource;

  /// No description provided for @backupErrorUnreachable.
  ///
  /// In de, this message translates to:
  /// **'Das Backupverzeichnis ist nicht erreichbar.'**
  String get backupErrorUnreachable;

  /// No description provided for @backupErrorFailed.
  ///
  /// In de, this message translates to:
  /// **'Die Datei konnte nicht geschrieben werden.'**
  String get backupErrorFailed;

  /// No description provided for @backupErrorConflict.
  ///
  /// In de, this message translates to:
  /// **'Dieser Dateiname wird schon verwendet.'**
  String get backupErrorConflict;

  /// No description provided for @backupErrorNotFound.
  ///
  /// In de, this message translates to:
  /// **'Die Datei gibt es nicht mehr.'**
  String get backupErrorNotFound;

  /// No description provided for @backupErrorPath.
  ///
  /// In de, this message translates to:
  /// **'Bitte einen gültigen Pfad mit der Endung .mp3 eingeben, Ordner mit / trennen.'**
  String get backupErrorPath;

  /// No description provided for @backupRulePath.
  ///
  /// In de, this message translates to:
  /// **'Nach der aktuellen Regel: {path}'**
  String backupRulePath(String path);

  /// No description provided for @backupRename.
  ///
  /// In de, this message translates to:
  /// **'Umbenennen'**
  String get backupRename;

  /// No description provided for @backupCreate.
  ///
  /// In de, this message translates to:
  /// **'Neu anlegen'**
  String get backupCreate;

  /// No description provided for @backupPath.
  ///
  /// In de, this message translates to:
  /// **'Pfad im Backup'**
  String get backupPath;

  /// No description provided for @backupRetry.
  ///
  /// In de, this message translates to:
  /// **'Erneut versuchen'**
  String get backupRetry;

  /// No description provided for @backupOverwrite.
  ///
  /// In de, this message translates to:
  /// **'Tags überschreiben'**
  String get backupOverwrite;

  /// No description provided for @backupLink.
  ///
  /// In de, this message translates to:
  /// **'Vorhandene Datei verknüpfen'**
  String get backupLink;

  /// No description provided for @backupUnlinkInfo.
  ///
  /// In de, this message translates to:
  /// **'Die Datei bleibt im Backup, wird aber nicht mehr aktualisiert.'**
  String get backupUnlinkInfo;

  /// No description provided for @backupChooseFile.
  ///
  /// In de, this message translates to:
  /// **'Datei im Backup auswählen'**
  String get backupChooseFile;

  /// No description provided for @backupChooseFileInfo.
  ///
  /// In de, this message translates to:
  /// **'Gezeigt wird das Backupverzeichnis des Servers.'**
  String get backupChooseFileInfo;

  /// No description provided for @backupFileLinked.
  ///
  /// In de, this message translates to:
  /// **'Bereits verknüpft'**
  String get backupFileLinked;

  /// No description provided for @backupFolderUp.
  ///
  /// In de, this message translates to:
  /// **'Übergeordneter Ordner'**
  String get backupFolderUp;

  /// No description provided for @backupFolderEmpty.
  ///
  /// In de, this message translates to:
  /// **'Keine Ordner oder MP3-Dateien.'**
  String get backupFolderEmpty;

  /// No description provided for @backupSelected.
  ///
  /// In de, this message translates to:
  /// **'{count} Aufnahmen werden gesichert.'**
  String backupSelected(int count);

  /// No description provided for @backupDeleteInfo.
  ///
  /// In de, this message translates to:
  /// **'Dateien im Backup bleiben erhalten. Noch nicht gesicherte Aufnahmen werden nicht mehr gesichert.'**
  String get backupDeleteInfo;

  /// No description provided for @backupProblems.
  ///
  /// In de, this message translates to:
  /// **'Backup: {count} Aufnahmen brauchen Aufmerksamkeit. Der Filter „Backup“ zeigt sie.'**
  String backupProblems(int count);

  /// No description provided for @backupDelayed.
  ///
  /// In de, this message translates to:
  /// **'Das Backupverzeichnis ist seit über einem Tag nicht erreichbar. {count} Aufnahmen warten.'**
  String backupDelayed(int count);

  /// No description provided for @backupWaitingCount.
  ///
  /// In de, this message translates to:
  /// **'{count} warten auf Backup'**
  String backupWaitingCount(int count);

  /// No description provided for @backupAddHyphen.
  ///
  /// In de, this message translates to:
  /// **'Bindestrich -'**
  String get backupAddHyphen;

  /// No description provided for @backupAddUnderscore.
  ///
  /// In de, this message translates to:
  /// **'Unterstrich _'**
  String get backupAddUnderscore;

  /// No description provided for @backupAddSpace.
  ///
  /// In de, this message translates to:
  /// **'Leerzeichen'**
  String get backupAddSpace;

  /// No description provided for @backupAddText.
  ///
  /// In de, this message translates to:
  /// **'Eigener Text'**
  String get backupAddText;

  /// No description provided for @backupRecordInfo.
  ///
  /// In de, this message translates to:
  /// **'Als MP3 mit Tags, die bei Änderungen aktualisiert werden.'**
  String get backupRecordInfo;

  /// No description provided for @backupReplacesTags.
  ///
  /// In de, this message translates to:
  /// **'Beim Speichern ersetzt MML die Tags dieser Datei. Audio, Name und Ort bleiben gleich.'**
  String get backupReplacesTags;

  /// No description provided for @backupResetPath.
  ///
  /// In de, this message translates to:
  /// **'Pfad zurücksetzen'**
  String get backupResetPath;

  /// No description provided for @backupUse.
  ///
  /// In de, this message translates to:
  /// **'Backup verwenden'**
  String get backupUse;

  /// No description provided for @backupUseInfo.
  ///
  /// In de, this message translates to:
  /// **'Aufnahmen auf NAS oder Netzwerkordner sichern'**
  String get backupUseInfo;

  /// No description provided for @backupUseOffInfo.
  ///
  /// In de, this message translates to:
  /// **'Es wird nichts gesichert. Vorhandene Dateien bleiben erhalten.'**
  String get backupUseOffInfo;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'ru', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
