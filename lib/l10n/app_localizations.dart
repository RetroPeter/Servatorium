import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L
/// returned by `L.of(context)`.
///
/// Applications need to include `L.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L.localizationsDelegates,
///   supportedLocales: L.supportedLocales,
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
/// be consistent with the languages listed in the L.supportedLocales
/// property.
abstract class L {
  L(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L of(BuildContext context) {
    return Localizations.of<L>(context, L)!;
  }

  static const LocalizationsDelegate<L> delegate = _LDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('de')];

  /// No description provided for @cancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In de, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @remove.
  ///
  /// In de, this message translates to:
  /// **'Entfernen'**
  String get remove;

  /// No description provided for @copy.
  ///
  /// In de, this message translates to:
  /// **'Kopieren'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In de, this message translates to:
  /// **'Kopiert'**
  String get copied;

  /// No description provided for @myServers.
  ///
  /// In de, this message translates to:
  /// **'Meine Server'**
  String get myServers;

  /// No description provided for @noServers.
  ///
  /// In de, this message translates to:
  /// **'Noch keine NAS eingerichtet'**
  String get noServers;

  /// No description provided for @noServersText.
  ///
  /// In de, this message translates to:
  /// **'Füge deine Synology mit Adresse und Konto hinzu.'**
  String get noServersText;

  /// No description provided for @addServer.
  ///
  /// In de, this message translates to:
  /// **'Server hinzufügen'**
  String get addServer;

  /// No description provided for @addAnother.
  ///
  /// In de, this message translates to:
  /// **'Weiteren Server hinzufügen'**
  String get addAnother;

  /// No description provided for @ownNetwork.
  ///
  /// In de, this message translates to:
  /// **'Eigenes Netz · unverschlüsselt (http)'**
  String get ownNetwork;

  /// No description provided for @encrypted.
  ///
  /// In de, this message translates to:
  /// **'Verschlüsselt (https)'**
  String get encrypted;

  /// No description provided for @credentialsStay.
  ///
  /// In de, this message translates to:
  /// **'Zugangsdaten bleiben nur auf diesem Gerät.'**
  String get credentialsStay;

  /// No description provided for @removeServerTitle.
  ///
  /// In de, this message translates to:
  /// **'{name} entfernen?'**
  String removeServerTitle(String name);

  /// No description provided for @removeServerText.
  ///
  /// In de, this message translates to:
  /// **'Adresse, Konto und Passwort werden von diesem Gerät gelöscht. An der NAS ändert sich nichts.'**
  String get removeServerText;

  /// No description provided for @address.
  ///
  /// In de, this message translates to:
  /// **'Adresse'**
  String get address;

  /// No description provided for @account.
  ///
  /// In de, this message translates to:
  /// **'Benutzername'**
  String get account;

  /// No description provided for @password.
  ///
  /// In de, this message translates to:
  /// **'Passwort'**
  String get password;

  /// No description provided for @otp.
  ///
  /// In de, this message translates to:
  /// **'Zwei-Faktor-Code'**
  String get otp;

  /// No description provided for @otpHelp.
  ///
  /// In de, this message translates to:
  /// **'Der Code wird nur einmal gebraucht. Danach kennt DSM diese App als Gerät.'**
  String get otpHelp;

  /// No description provided for @connect.
  ///
  /// In de, this message translates to:
  /// **'Prüfen und verbinden'**
  String get connect;

  /// No description provided for @connectSubtitle.
  ///
  /// In de, this message translates to:
  /// **'NAS hinzufügen · Synology DSM'**
  String get connectSubtitle;

  /// No description provided for @savedAfterLogin.
  ///
  /// In de, this message translates to:
  /// **'Gespeichert wird erst nach erfolgreicher Anmeldung'**
  String get savedAfterLogin;

  /// No description provided for @tabDevice.
  ///
  /// In de, this message translates to:
  /// **'Gerät'**
  String get tabDevice;

  /// No description provided for @tabStorage.
  ///
  /// In de, this message translates to:
  /// **'Speicher'**
  String get tabStorage;

  /// No description provided for @tabServices.
  ///
  /// In de, this message translates to:
  /// **'Dienste'**
  String get tabServices;

  /// No description provided for @tabLogs.
  ///
  /// In de, this message translates to:
  /// **'Protokolle'**
  String get tabLogs;

  /// No description provided for @allGood.
  ///
  /// In de, this message translates to:
  /// **'In Ordnung'**
  String get allGood;

  /// No description provided for @healthy.
  ///
  /// In de, this message translates to:
  /// **'Gesund'**
  String get healthy;

  /// No description provided for @problem.
  ///
  /// In de, this message translates to:
  /// **'Problem'**
  String get problem;

  /// No description provided for @running.
  ///
  /// In de, this message translates to:
  /// **'Betrieb'**
  String get running;

  /// No description provided for @runningSince.
  ///
  /// In de, this message translates to:
  /// **'{days, plural, =0{Betrieb · seit heute} =1{Betrieb · seit 1 Tag} other{Betrieb · seit {days} Tagen}}'**
  String runningSince(int days);

  /// No description provided for @network.
  ///
  /// In de, this message translates to:
  /// **'Netzwerk'**
  String get network;

  /// No description provided for @diskSemantics.
  ///
  /// In de, this message translates to:
  /// **'{name}, {temp} Grad, {state}'**
  String diskSemantics(String name, int temp, String state);

  /// No description provided for @volume.
  ///
  /// In de, this message translates to:
  /// **'Volume {number}'**
  String volume(String number);

  /// No description provided for @nearlyFull.
  ///
  /// In de, this message translates to:
  /// **'Fast voll'**
  String get nearlyFull;

  /// No description provided for @freeOf.
  ///
  /// In de, this message translates to:
  /// **'{free} frei von {total}'**
  String freeOf(String free, String total);

  /// No description provided for @cpu.
  ///
  /// In de, this message translates to:
  /// **'CPU'**
  String get cpu;

  /// No description provided for @ram.
  ///
  /// In de, this message translates to:
  /// **'RAM'**
  String get ram;

  /// No description provided for @temperature.
  ///
  /// In de, this message translates to:
  /// **'Temperatur'**
  String get temperature;

  /// No description provided for @containers.
  ///
  /// In de, this message translates to:
  /// **'Container'**
  String get containers;

  /// No description provided for @containersRunning.
  ///
  /// In de, this message translates to:
  /// **'{count} laufen'**
  String containersRunning(int count);

  /// No description provided for @containersSummary.
  ///
  /// In de, this message translates to:
  /// **'{on} laufen · {off} gestoppt'**
  String containersSummary(int on, int off);

  /// No description provided for @tasks.
  ///
  /// In de, this message translates to:
  /// **'Aufgaben'**
  String get tasks;

  /// No description provided for @users.
  ///
  /// In de, this message translates to:
  /// **'Benutzer'**
  String get users;

  /// No description provided for @activeSummary.
  ///
  /// In de, this message translates to:
  /// **'{on} aktiv · {off} deaktiviert'**
  String activeSummary(int on, int off);

  /// No description provided for @restart.
  ///
  /// In de, this message translates to:
  /// **'Neustart'**
  String get restart;

  /// No description provided for @shutdown.
  ///
  /// In de, this message translates to:
  /// **'Herunterfahren'**
  String get shutdown;

  /// No description provided for @smartTest.
  ///
  /// In de, this message translates to:
  /// **'S.M.A.R.T.-Test'**
  String get smartTest;

  /// No description provided for @restartTitle.
  ///
  /// In de, this message translates to:
  /// **'{name} neu starten?'**
  String restartTitle(String name);

  /// No description provided for @restartText.
  ///
  /// In de, this message translates to:
  /// **'Laufende Dienste und Container werden beendet. Der Neustart dauert einige Minuten.'**
  String get restartText;

  /// No description provided for @restartYes.
  ///
  /// In de, this message translates to:
  /// **'Neu starten'**
  String get restartYes;

  /// No description provided for @restartSent.
  ///
  /// In de, this message translates to:
  /// **'Neustart ausgelöst. Die NAS ist einige Minuten nicht erreichbar.'**
  String get restartSent;

  /// No description provided for @shutdownTitle.
  ///
  /// In de, this message translates to:
  /// **'{name} herunterfahren?'**
  String shutdownTitle(String name);

  /// No description provided for @shutdownText.
  ///
  /// In de, this message translates to:
  /// **'Danach lässt sie sich nur am Gerät oder per Wake on LAN wieder einschalten.'**
  String get shutdownText;

  /// No description provided for @shutdownSent.
  ///
  /// In de, this message translates to:
  /// **'Herunterfahren ausgelöst.'**
  String get shutdownSent;

  /// No description provided for @diagnosis.
  ///
  /// In de, this message translates to:
  /// **'Diagnose'**
  String get diagnosis;

  /// No description provided for @diagnosisText.
  ///
  /// In de, this message translates to:
  /// **'Die letzten Antworten der NAS, zum Weitergeben bei Fehlern. Seriennummern, Netzadressen und Kennungen sind unkenntlich, vom Protokoll stehen nur drei Einträge ohne Wortlaut drin. Namen von Containern, Benutzern, Aufgaben, Freigaben und Paketen stehen im Text.'**
  String get diagnosisText;

  /// No description provided for @drives.
  ///
  /// In de, this message translates to:
  /// **'Laufwerke'**
  String get drives;

  /// No description provided for @drivesHealthy.
  ///
  /// In de, this message translates to:
  /// **'{ok} von {all} gesund'**
  String drivesHealthy(int ok, int all);

  /// No description provided for @drive.
  ///
  /// In de, this message translates to:
  /// **'Laufwerk {slot}'**
  String drive(int slot);

  /// No description provided for @model.
  ///
  /// In de, this message translates to:
  /// **'Modell'**
  String get model;

  /// No description provided for @size.
  ///
  /// In de, this message translates to:
  /// **'Größe'**
  String get size;

  /// No description provided for @state.
  ///
  /// In de, this message translates to:
  /// **'Zustand'**
  String get state;

  /// No description provided for @smartState.
  ///
  /// In de, this message translates to:
  /// **'S.M.A.R.T.-Status'**
  String get smartState;

  /// No description provided for @noDrives.
  ///
  /// In de, this message translates to:
  /// **'Keine Laufwerke gemeldet'**
  String get noDrives;

  /// No description provided for @projects.
  ///
  /// In de, this message translates to:
  /// **'Projekte'**
  String get projects;

  /// No description provided for @projectsSummary.
  ///
  /// In de, this message translates to:
  /// **'{on} läuft · {off} gestoppt'**
  String projectsSummary(int on, int off);

  /// No description provided for @projectContainers.
  ///
  /// In de, this message translates to:
  /// **'{count} Container'**
  String projectContainers(int count);

  /// No description provided for @logTime.
  ///
  /// In de, this message translates to:
  /// **'Zeit'**
  String get logTime;

  /// No description provided for @logLevel.
  ///
  /// In de, this message translates to:
  /// **'Stufe'**
  String get logLevel;

  /// No description provided for @logType.
  ///
  /// In de, this message translates to:
  /// **'Art'**
  String get logType;

  /// No description provided for @logWho.
  ///
  /// In de, this message translates to:
  /// **'Von'**
  String get logWho;

  /// No description provided for @logText.
  ///
  /// In de, this message translates to:
  /// **'Meldung'**
  String get logText;

  /// No description provided for @levelInfo.
  ///
  /// In de, this message translates to:
  /// **'Info'**
  String get levelInfo;

  /// No description provided for @levelWarning.
  ///
  /// In de, this message translates to:
  /// **'Warnung'**
  String get levelWarning;

  /// No description provided for @levelError.
  ///
  /// In de, this message translates to:
  /// **'Fehler'**
  String get levelError;

  /// No description provided for @noSelection.
  ///
  /// In de, this message translates to:
  /// **'Links etwas auswählen'**
  String get noSelection;

  /// No description provided for @stateRunning.
  ///
  /// In de, this message translates to:
  /// **'Läuft'**
  String get stateRunning;

  /// No description provided for @stateStopped.
  ///
  /// In de, this message translates to:
  /// **'Gestoppt'**
  String get stateStopped;

  /// No description provided for @start.
  ///
  /// In de, this message translates to:
  /// **'Starten'**
  String get start;

  /// No description provided for @stop.
  ///
  /// In de, this message translates to:
  /// **'Stoppen'**
  String get stop;

  /// No description provided for @containerNote.
  ///
  /// In de, this message translates to:
  /// **'Stoppen und Starten wirken sofort auf der NAS. Der Zustand wird danach neu abgefragt.'**
  String get containerNote;

  /// No description provided for @noContainerManager.
  ///
  /// In de, this message translates to:
  /// **'Container Manager ist nicht installiert'**
  String get noContainerManager;

  /// No description provided for @noEntries.
  ///
  /// In de, this message translates to:
  /// **'Keine Einträge'**
  String get noEntries;

  /// No description provided for @active.
  ///
  /// In de, this message translates to:
  /// **'Aktiv'**
  String get active;

  /// No description provided for @disabled.
  ///
  /// In de, this message translates to:
  /// **'Deaktiviert'**
  String get disabled;

  /// No description provided for @tasksNote.
  ///
  /// In de, this message translates to:
  /// **'Aufgaben werden hier nur angezeigt. Ändern und Ausführen bleibt in DSM.'**
  String get tasksNote;

  /// No description provided for @usersNote.
  ///
  /// In de, this message translates to:
  /// **'Benutzer werden hier nur angezeigt. Anlegen und Ändern bleibt in DSM.'**
  String get usersNote;

  /// No description provided for @logsAll.
  ///
  /// In de, this message translates to:
  /// **'Alle'**
  String get logsAll;

  /// No description provided for @logsWarnings.
  ///
  /// In de, this message translates to:
  /// **'Warnungen'**
  String get logsWarnings;

  /// No description provided for @logsErrors.
  ///
  /// In de, this message translates to:
  /// **'Fehler'**
  String get logsErrors;

  /// No description provided for @logsNone.
  ///
  /// In de, this message translates to:
  /// **'Keine {kind} unter den neuesten {count}'**
  String logsNone(String kind, int count);

  /// No description provided for @errNetwork.
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung'**
  String get errNetwork;

  /// No description provided for @errCredentials.
  ///
  /// In de, this message translates to:
  /// **'Benutzername oder Passwort ist falsch.'**
  String get errCredentials;

  /// No description provided for @errAccountDisabled.
  ///
  /// In de, this message translates to:
  /// **'Das Konto ist deaktiviert.'**
  String get errAccountDisabled;

  /// No description provided for @errForbidden.
  ///
  /// In de, this message translates to:
  /// **'Dem Konto fehlt das Recht dafür. Es muss in DSM zur Gruppe der Administratoren gehören.'**
  String get errForbidden;

  /// No description provided for @errOtpRequired.
  ///
  /// In de, this message translates to:
  /// **'DSM verlangt einen Zwei-Faktor-Code.'**
  String get errOtpRequired;

  /// No description provided for @errOtpEnforced.
  ///
  /// In de, this message translates to:
  /// **'Für dieses Konto verlangt DSM die Zwei-Faktor-Anmeldung. Sie muss zuerst in DSM eingerichtet werden.'**
  String get errOtpEnforced;

  /// No description provided for @errOtpWrong.
  ///
  /// In de, this message translates to:
  /// **'Der Zwei-Faktor-Code ist falsch oder abgelaufen.'**
  String get errOtpWrong;

  /// No description provided for @errBlocked.
  ///
  /// In de, this message translates to:
  /// **'DSM hat diese Verbindung nach zu vielen Versuchen gesperrt.'**
  String get errBlocked;

  /// No description provided for @errPasswordExpired.
  ///
  /// In de, this message translates to:
  /// **'Das Passwort ist abgelaufen und muss in DSM geändert werden.'**
  String get errPasswordExpired;

  /// No description provided for @errInvalidUrl.
  ///
  /// In de, this message translates to:
  /// **'Das ist keine gültige Adresse.'**
  String get errInvalidUrl;

  /// No description provided for @errHttpsRequired.
  ///
  /// In de, this message translates to:
  /// **'Außerhalb des eigenen Netzes geht nur https.'**
  String get errHttpsRequired;

  /// No description provided for @errCertificate.
  ///
  /// In de, this message translates to:
  /// **'Das Zertifikat der NAS ist nicht vertrauenswürdig (selbst ausgestellt, abgelaufen oder für einen anderen Namen). Die App weicht nicht auf http aus.'**
  String get errCertificate;

  /// No description provided for @errWrongServer.
  ///
  /// In de, this message translates to:
  /// **'Unter dieser Adresse antwortet keine Synology NAS. Fehlt der Port (meist 5001 für https, 5000 für http)?'**
  String get errWrongServer;

  /// No description provided for @errNotSupported.
  ///
  /// In de, this message translates to:
  /// **'Diese NAS bietet die Funktion nicht an.'**
  String get errNotSupported;

  /// No description provided for @errRefused.
  ///
  /// In de, this message translates to:
  /// **'Die NAS hat den Befehl abgelehnt. Oft läuft noch eine virtuelle Maschine oder eine Aufgabe.'**
  String get errRefused;

  /// No description provided for @errUnknown.
  ///
  /// In de, this message translates to:
  /// **'Fehler: {code}'**
  String errUnknown(String code);

  /// No description provided for @errUnexpected.
  ///
  /// In de, this message translates to:
  /// **'Unerwartete Antwort der NAS: {detail}'**
  String errUnexpected(String detail);

  /// No description provided for @m2.
  ///
  /// In de, this message translates to:
  /// **'Im Gerät · M.2-Steckplätze'**
  String get m2;

  /// No description provided for @system.
  ///
  /// In de, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @serial.
  ///
  /// In de, this message translates to:
  /// **'Seriennummer'**
  String get serial;

  /// No description provided for @dsmVersion.
  ///
  /// In de, this message translates to:
  /// **'DSM'**
  String get dsmVersion;

  /// No description provided for @uptime.
  ///
  /// In de, this message translates to:
  /// **'Laufzeit'**
  String get uptime;

  /// No description provided for @uptimeValue.
  ///
  /// In de, this message translates to:
  /// **'{days} Tage {hours} Std.'**
  String uptimeValue(int days, int hours);

  /// No description provided for @systemTime.
  ///
  /// In de, this message translates to:
  /// **'Uhrzeit der NAS'**
  String get systemTime;

  /// No description provided for @processor.
  ///
  /// In de, this message translates to:
  /// **'Prozessor'**
  String get processor;

  /// No description provided for @activity.
  ///
  /// In de, this message translates to:
  /// **'Auslastung'**
  String get activity;

  /// No description provided for @cpuUser.
  ///
  /// In de, this message translates to:
  /// **'Benutzer'**
  String get cpuUser;

  /// No description provided for @cpuSystem.
  ///
  /// In de, this message translates to:
  /// **'System'**
  String get cpuSystem;

  /// No description provided for @cpuOther.
  ///
  /// In de, this message translates to:
  /// **'Sonstige'**
  String get cpuOther;

  /// No description provided for @loadAverage.
  ///
  /// In de, this message translates to:
  /// **'Last 1 · 5 · 15 min'**
  String get loadAverage;

  /// No description provided for @loadNow.
  ///
  /// In de, this message translates to:
  /// **'Last {value}'**
  String loadNow(String value);

  /// No description provided for @memory.
  ///
  /// In de, this message translates to:
  /// **'Arbeitsspeicher'**
  String get memory;

  /// No description provided for @installed.
  ///
  /// In de, this message translates to:
  /// **'Eingebaut'**
  String get installed;

  /// No description provided for @used.
  ///
  /// In de, this message translates to:
  /// **'Belegt'**
  String get used;

  /// No description provided for @memoryFree.
  ///
  /// In de, this message translates to:
  /// **'Frei'**
  String get memoryFree;

  /// No description provided for @memoryCached.
  ///
  /// In de, this message translates to:
  /// **'Zwischenspeicher'**
  String get memoryCached;

  /// No description provided for @swap.
  ///
  /// In de, this message translates to:
  /// **'Auslagerung'**
  String get swap;

  /// No description provided for @status.
  ///
  /// In de, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @alarm.
  ///
  /// In de, this message translates to:
  /// **'Alarm'**
  String get alarm;

  /// No description provided for @alarmOff.
  ///
  /// In de, this message translates to:
  /// **'aus'**
  String get alarmOff;

  /// No description provided for @tempWarning.
  ///
  /// In de, this message translates to:
  /// **'Temperaturwarnung'**
  String get tempWarning;

  /// No description provided for @linkOn.
  ///
  /// In de, this message translates to:
  /// **'verbunden'**
  String get linkOn;

  /// No description provided for @linkOff.
  ///
  /// In de, this message translates to:
  /// **'getrennt'**
  String get linkOff;

  /// No description provided for @empty.
  ///
  /// In de, this message translates to:
  /// **'leer'**
  String get empty;

  /// No description provided for @bayPosition.
  ///
  /// In de, this message translates to:
  /// **'Sitzt in Schacht {slot}'**
  String bayPosition(int slot);

  /// No description provided for @emptyBay.
  ///
  /// In de, this message translates to:
  /// **'Schacht {slot}, leer'**
  String emptyBay(int slot);

  /// No description provided for @vendor.
  ///
  /// In de, this message translates to:
  /// **'Hersteller'**
  String get vendor;

  /// No description provided for @firmware.
  ///
  /// In de, this message translates to:
  /// **'Firmware'**
  String get firmware;

  /// No description provided for @connection.
  ///
  /// In de, this message translates to:
  /// **'Anschluss'**
  String get connection;

  /// No description provided for @location.
  ///
  /// In de, this message translates to:
  /// **'Einbauort'**
  String get location;

  /// No description provided for @usage.
  ///
  /// In de, this message translates to:
  /// **'Verwendung'**
  String get usage;

  /// No description provided for @remainLife.
  ///
  /// In de, this message translates to:
  /// **'Restlebensdauer'**
  String get remainLife;

  /// No description provided for @unc.
  ///
  /// In de, this message translates to:
  /// **'Nicht korrigierbare Fehler'**
  String get unc;

  /// No description provided for @read.
  ///
  /// In de, this message translates to:
  /// **'Lesen'**
  String get read;

  /// No description provided for @write.
  ///
  /// In de, this message translates to:
  /// **'Schreiben'**
  String get write;

  /// No description provided for @notPossible.
  ///
  /// In de, this message translates to:
  /// **'nicht möglich'**
  String get notPossible;

  /// No description provided for @pool.
  ///
  /// In de, this message translates to:
  /// **'Speicherpool {number}'**
  String pool(int number);

  /// No description provided for @raid.
  ///
  /// In de, this message translates to:
  /// **'RAID-Typ'**
  String get raid;

  /// No description provided for @capacity.
  ///
  /// In de, this message translates to:
  /// **'Kapazität'**
  String get capacity;

  /// No description provided for @lastScrub.
  ///
  /// In de, this message translates to:
  /// **'Letzte Datenbereinigung'**
  String get lastScrub;

  /// No description provided for @drivesIntact.
  ///
  /// In de, this message translates to:
  /// **'{ok} von {all} intakt'**
  String drivesIntact(int ok, int all);

  /// No description provided for @fileSystem.
  ///
  /// In de, this message translates to:
  /// **'Dateisystem'**
  String get fileSystem;

  /// No description provided for @path.
  ///
  /// In de, this message translates to:
  /// **'Pfad'**
  String get path;

  /// No description provided for @onPool.
  ///
  /// In de, this message translates to:
  /// **'Liegt auf'**
  String get onPool;

  /// No description provided for @yes.
  ///
  /// In de, this message translates to:
  /// **'ja'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In de, this message translates to:
  /// **'nein'**
  String get no;

  /// No description provided for @cache.
  ///
  /// In de, this message translates to:
  /// **'SSD-Cache'**
  String get cache;

  /// No description provided for @forVolume.
  ///
  /// In de, this message translates to:
  /// **'Beschleunigt'**
  String get forVolume;

  /// No description provided for @mode.
  ///
  /// In de, this message translates to:
  /// **'Modus'**
  String get mode;

  /// No description provided for @cacheReadWrite.
  ///
  /// In de, this message translates to:
  /// **'Lesen und Schreiben'**
  String get cacheReadWrite;

  /// No description provided for @cacheReadOnly.
  ///
  /// In de, this message translates to:
  /// **'Nur Lesen'**
  String get cacheReadOnly;

  /// No description provided for @hitRate.
  ///
  /// In de, this message translates to:
  /// **'Trefferquote'**
  String get hitRate;

  /// No description provided for @hitRateWrite.
  ///
  /// In de, this message translates to:
  /// **'Trefferquote Schreiben'**
  String get hitRateWrite;

  /// No description provided for @image.
  ///
  /// In de, this message translates to:
  /// **'Image'**
  String get image;

  /// No description provided for @selfCheck.
  ///
  /// In de, this message translates to:
  /// **'Selbstprüfung'**
  String get selfCheck;

  /// No description provided for @started.
  ///
  /// In de, this message translates to:
  /// **'Gestartet'**
  String get started;

  /// No description provided for @project.
  ///
  /// In de, this message translates to:
  /// **'Projekt'**
  String get project;

  /// No description provided for @command.
  ///
  /// In de, this message translates to:
  /// **'Befehl'**
  String get command;

  /// No description provided for @nextRun.
  ///
  /// In de, this message translates to:
  /// **'Nächster Lauf: {when}'**
  String nextRun(String when);

  /// No description provided for @atBoot.
  ///
  /// In de, this message translates to:
  /// **'beim Hochfahren'**
  String get atBoot;

  /// No description provided for @logsScope.
  ///
  /// In de, this message translates to:
  /// **'Geladen: die neuesten {shown} von {total} Einträgen'**
  String logsScope(int shown, int total);

  /// No description provided for @explore.
  ///
  /// In de, this message translates to:
  /// **'Weitere Angaben abfragen'**
  String get explore;

  /// No description provided for @exploreText.
  ///
  /// In de, this message translates to:
  /// **'Fragt die NAS nur lesend nach Dingen, die die App noch nicht zeigt (Netzwerk, Dienste, S.M.A.R.T., Sicherungen) und hängt die Antworten an die Diagnose an. Das dauert bis zu einer halben Minute; bitte erst kopieren, wenn „Fertig“ erscheint.'**
  String get exploreText;

  /// No description provided for @exploreDone.
  ///
  /// In de, this message translates to:
  /// **'Fertig. Die Antworten stehen jetzt in der Diagnose.'**
  String get exploreDone;

  /// No description provided for @volumeEncrypted.
  ///
  /// In de, this message translates to:
  /// **'Verschlüsselt'**
  String get volumeEncrypted;

  /// No description provided for @cpuType.
  ///
  /// In de, this message translates to:
  /// **'Typ'**
  String get cpuType;

  /// No description provided for @cores.
  ///
  /// In de, this message translates to:
  /// **'Kerne'**
  String get cores;

  /// No description provided for @clock.
  ///
  /// In de, this message translates to:
  /// **'Takt'**
  String get clock;

  /// No description provided for @firmwareDate.
  ///
  /// In de, this message translates to:
  /// **'Firmware vom'**
  String get firmwareDate;

  /// No description provided for @timeZone.
  ///
  /// In de, this message translates to:
  /// **'Zeitzone'**
  String get timeZone;

  /// No description provided for @ntpServer.
  ///
  /// In de, this message translates to:
  /// **'Zeitserver'**
  String get ntpServer;

  /// No description provided for @cardSlot.
  ///
  /// In de, this message translates to:
  /// **'Steckplatz {slot}'**
  String cardSlot(String slot);

  /// No description provided for @usbDevices.
  ///
  /// In de, this message translates to:
  /// **'USB-Geräte'**
  String get usbDevices;

  /// No description provided for @operation.
  ///
  /// In de, this message translates to:
  /// **'Betrieb'**
  String get operation;

  /// No description provided for @systemState.
  ///
  /// In de, this message translates to:
  /// **'System'**
  String get systemState;

  /// No description provided for @crashed.
  ///
  /// In de, this message translates to:
  /// **'abgestürzt'**
  String get crashed;

  /// No description provided for @updateReady.
  ///
  /// In de, this message translates to:
  /// **'Update geladen'**
  String get updateReady;

  /// No description provided for @fan.
  ///
  /// In de, this message translates to:
  /// **'Lüfter'**
  String get fan;

  /// No description provided for @fanCool.
  ///
  /// In de, this message translates to:
  /// **'Kühlmodus'**
  String get fanCool;

  /// No description provided for @fanQuiet.
  ///
  /// In de, this message translates to:
  /// **'Leiser Modus'**
  String get fanQuiet;

  /// No description provided for @fanFull.
  ///
  /// In de, this message translates to:
  /// **'Volle Drehzahl'**
  String get fanFull;

  /// No description provided for @ups.
  ///
  /// In de, this message translates to:
  /// **'USV'**
  String get ups;

  /// No description provided for @upsOff.
  ///
  /// In de, this message translates to:
  /// **'nicht eingerichtet'**
  String get upsOff;

  /// No description provided for @upsDisconnected.
  ///
  /// In de, this message translates to:
  /// **'nicht verbunden'**
  String get upsDisconnected;

  /// No description provided for @externalDrives.
  ///
  /// In de, this message translates to:
  /// **'Externe Datenträger'**
  String get externalDrives;

  /// No description provided for @externalCount.
  ///
  /// In de, this message translates to:
  /// **'USB {usb} · eSATA {esata}'**
  String externalCount(int usb, int esata);

  /// No description provided for @exploreProgress.
  ///
  /// In de, this message translates to:
  /// **'{done} von {total} Abrufen …'**
  String exploreProgress(int done, int total);

  /// No description provided for @stateTile.
  ///
  /// In de, this message translates to:
  /// **'Zustand'**
  String get stateTile;

  /// No description provided for @history.
  ///
  /// In de, this message translates to:
  /// **'Verlauf'**
  String get history;

  /// No description provided for @historySinceOpen.
  ///
  /// In de, this message translates to:
  /// **'seit dem Öffnen'**
  String get historySinceOpen;

  /// No description provided for @historyQuarter.
  ///
  /// In de, this message translates to:
  /// **'letzte 15 min'**
  String get historyQuarter;

  /// No description provided for @cpuPeak.
  ///
  /// In de, this message translates to:
  /// **'{now} % · Spitze {peak} %'**
  String cpuPeak(int now, int peak);

  /// No description provided for @ramOf.
  ///
  /// In de, this message translates to:
  /// **'{percent} % von {size}'**
  String ramOf(int percent, String size);

  /// No description provided for @networkDown.
  ///
  /// In de, this message translates to:
  /// **'Netzwerk ↓'**
  String get networkDown;

  /// No description provided for @messages.
  ///
  /// In de, this message translates to:
  /// **'Meldungen'**
  String get messages;

  /// No description provided for @messagesSummary.
  ///
  /// In de, this message translates to:
  /// **'{errors, plural, =0{} =1{1 Fehler · } other{{errors} Fehler · }}{warnings, plural, =1{1 Warnung} other{{warnings} Warnungen}}'**
  String messagesSummary(int errors, int warnings);

  /// No description provided for @messagesNone.
  ///
  /// In de, this message translates to:
  /// **'keine Warnungen'**
  String get messagesNone;

  /// No description provided for @securityTitle.
  ///
  /// In de, this message translates to:
  /// **'System und Sicherheit'**
  String get securityTitle;

  /// No description provided for @dsmUpdate.
  ///
  /// In de, this message translates to:
  /// **'DSM-Update'**
  String get dsmUpdate;

  /// No description provided for @updateAvailable.
  ///
  /// In de, this message translates to:
  /// **'verfügbar'**
  String get updateAvailable;

  /// No description provided for @updateNone.
  ///
  /// In de, this message translates to:
  /// **'keins verfügbar'**
  String get updateNone;

  /// No description provided for @securityAdvisor.
  ///
  /// In de, this message translates to:
  /// **'Sicherheitsberater'**
  String get securityAdvisor;

  /// No description provided for @scanSafe.
  ///
  /// In de, this message translates to:
  /// **'sicher'**
  String get scanSafe;

  /// No description provided for @scanRisk.
  ///
  /// In de, this message translates to:
  /// **'Risiko gefunden'**
  String get scanRisk;

  /// No description provided for @scanOutOfDate.
  ///
  /// In de, this message translates to:
  /// **'veraltet'**
  String get scanOutOfDate;

  /// No description provided for @certificate.
  ///
  /// In de, this message translates to:
  /// **'Zertifikat'**
  String get certificate;

  /// No description provided for @certValidTill.
  ///
  /// In de, this message translates to:
  /// **'gültig bis {date}'**
  String certValidTill(String date);

  /// No description provided for @certExpired.
  ///
  /// In de, this message translates to:
  /// **'abgelaufen'**
  String get certExpired;

  /// No description provided for @certBroken.
  ///
  /// In de, this message translates to:
  /// **'fehlerhaft'**
  String get certBroken;

  /// No description provided for @ddnsOk.
  ///
  /// In de, this message translates to:
  /// **'verbunden'**
  String get ddnsOk;

  /// No description provided for @ddnsFailed.
  ///
  /// In de, this message translates to:
  /// **'Fehler bei der Aktualisierung'**
  String get ddnsFailed;

  /// No description provided for @notSetUp.
  ///
  /// In de, this message translates to:
  /// **'nicht eingerichtet'**
  String get notSetUp;

  /// No description provided for @switchedOn.
  ///
  /// In de, this message translates to:
  /// **'ein'**
  String get switchedOn;

  /// No description provided for @switchedOff.
  ///
  /// In de, this message translates to:
  /// **'aus'**
  String get switchedOff;

  /// No description provided for @packages.
  ///
  /// In de, this message translates to:
  /// **'Pakete'**
  String get packages;

  /// No description provided for @shares.
  ///
  /// In de, this message translates to:
  /// **'Freigaben'**
  String get shares;

  /// No description provided for @connections.
  ///
  /// In de, this message translates to:
  /// **'Gerade angemeldet'**
  String get connections;

  /// No description provided for @connectedSince.
  ///
  /// In de, this message translates to:
  /// **'seit {time}'**
  String connectedSince(String time);

  /// No description provided for @problemWhere.
  ///
  /// In de, this message translates to:
  /// **'Problem · {what}'**
  String problemWhere(String what);

  /// No description provided for @unavailable.
  ///
  /// In de, this message translates to:
  /// **'nicht abrufbar'**
  String get unavailable;

  /// No description provided for @smartTitle.
  ///
  /// In de, this message translates to:
  /// **'S.M.A.R.T.'**
  String get smartTitle;

  /// No description provided for @powerOnHours.
  ///
  /// In de, this message translates to:
  /// **'Betriebsstunden'**
  String get powerOnHours;

  /// No description provided for @hoursValue.
  ///
  /// In de, this message translates to:
  /// **'{hours} h'**
  String hoursValue(String hours);

  /// No description provided for @lastTest.
  ///
  /// In de, this message translates to:
  /// **'Letzter Test'**
  String get lastTest;

  /// No description provided for @noTestYet.
  ///
  /// In de, this message translates to:
  /// **'noch keiner'**
  String get noTestYet;

  /// No description provided for @testPassed.
  ///
  /// In de, this message translates to:
  /// **'In Ordnung'**
  String get testPassed;

  /// No description provided for @testRunning.
  ///
  /// In de, this message translates to:
  /// **'Test läuft'**
  String get testRunning;

  /// No description provided for @testRemain.
  ///
  /// In de, this message translates to:
  /// **'Test läuft · noch {percent} %'**
  String testRemain(int percent);

  /// No description provided for @startQuickTest.
  ///
  /// In de, this message translates to:
  /// **'Schnelltest starten'**
  String get startQuickTest;

  /// No description provided for @quickTestTitle.
  ///
  /// In de, this message translates to:
  /// **'Schnelltest an {name} starten?'**
  String quickTestTitle(String name);

  /// No description provided for @quickTestText.
  ///
  /// In de, this message translates to:
  /// **'Das Laufwerk prüft sich etwa eine Minute lang selbst. Daten bleiben unverändert, die NAS läuft normal weiter.'**
  String get quickTestText;

  /// No description provided for @quickTestYes.
  ///
  /// In de, this message translates to:
  /// **'Starten'**
  String get quickTestYes;

  /// No description provided for @quickTestStarted.
  ///
  /// In de, this message translates to:
  /// **'Schnelltest gestartet'**
  String get quickTestStarted;

  /// No description provided for @smartValues.
  ///
  /// In de, this message translates to:
  /// **'Einzelwerte'**
  String get smartValues;

  /// No description provided for @showAllValues.
  ///
  /// In de, this message translates to:
  /// **'Alle {count} Werte zeigen'**
  String showAllValues(int count);

  /// No description provided for @showLess.
  ///
  /// In de, this message translates to:
  /// **'Weniger zeigen'**
  String get showLess;

  /// No description provided for @packagesState.
  ///
  /// In de, this message translates to:
  /// **'{running} laufen · {stopped} gestoppt'**
  String packagesState(int running, int stopped);

  /// No description provided for @packageUpdates.
  ///
  /// In de, this message translates to:
  /// **'Paket-Updates'**
  String get packageUpdates;

  /// No description provided for @packageUpdatesAvailable.
  ///
  /// In de, this message translates to:
  /// **'{count} verfügbar'**
  String packageUpdatesAvailable(int count);

  /// No description provided for @packagesNote.
  ///
  /// In de, this message translates to:
  /// **'Pakete werden hier nur angezeigt. Installieren, Aktualisieren und Starten bleibt im Paket-Zentrum.'**
  String get packagesNote;

  /// No description provided for @packageUpdateTo.
  ///
  /// In de, this message translates to:
  /// **'Update auf {version}'**
  String packageUpdateTo(String version);

  /// No description provided for @packageUpdatesShort.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Update} other{{count} Updates}}'**
  String packageUpdatesShort(int count);
}

class _LDelegate extends LocalizationsDelegate<L> {
  const _LDelegate();

  @override
  Future<L> load(Locale locale) {
    return SynchronousFuture<L>(lookupL(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de'].contains(locale.languageCode);

  @override
  bool shouldReload(_LDelegate old) => false;
}

L lookupL(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return LDe();
  }

  throw FlutterError(
    'L.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
