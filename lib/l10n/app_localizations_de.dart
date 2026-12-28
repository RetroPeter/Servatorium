// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class LDe extends L {
  LDe([String locale = 'de']) : super(locale);

  @override
  String get cancel => 'Abbrechen';

  @override
  String get ok => 'OK';

  @override
  String get remove => 'Entfernen';

  @override
  String get copy => 'Kopieren';

  @override
  String get copied => 'Kopiert';

  @override
  String get myServers => 'Meine Server';

  @override
  String get noServers => 'Noch keine NAS eingerichtet';

  @override
  String get noServersText =>
      'Füge deine Synology mit Adresse und Konto hinzu.';

  @override
  String get addServer => 'Server hinzufügen';

  @override
  String get addAnother => 'Weiteren Server hinzufügen';

  @override
  String get ownNetwork => 'Eigenes Netz · unverschlüsselt (http)';

  @override
  String get encrypted => 'Verschlüsselt (https)';

  @override
  String get credentialsStay => 'Zugangsdaten bleiben nur auf diesem Gerät.';

  @override
  String removeServerTitle(String name) {
    return '$name entfernen?';
  }

  @override
  String get removeServerText =>
      'Adresse, Konto und Passwort werden von diesem Gerät gelöscht. An der NAS ändert sich nichts.';

  @override
  String get address => 'Adresse';

  @override
  String get account => 'Benutzername';

  @override
  String get password => 'Passwort';

  @override
  String get otp => 'Zwei-Faktor-Code';

  @override
  String get otpHelp =>
      'Der Code wird nur einmal gebraucht. Danach kennt DSM diese App als Gerät.';

  @override
  String get connect => 'Prüfen und verbinden';

  @override
  String get connectSubtitle => 'NAS hinzufügen · Synology DSM';

  @override
  String get savedAfterLogin =>
      'Gespeichert wird erst nach erfolgreicher Anmeldung';

  @override
  String get tabDevice => 'Gerät';

  @override
  String get tabStorage => 'Speicher';

  @override
  String get tabServices => 'Dienste';

  @override
  String get tabLogs => 'Protokolle';

  @override
  String get allGood => 'In Ordnung';

  @override
  String get healthy => 'Gesund';

  @override
  String get problem => 'Problem';

  @override
  String get running => 'Betrieb';

  @override
  String runningSince(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Betrieb · seit $days Tagen',
      one: 'Betrieb · seit 1 Tag',
      zero: 'Betrieb · seit heute',
    );
    return '$_temp0';
  }

  @override
  String get network => 'Netzwerk';

  @override
  String diskSemantics(String name, int temp, String state) {
    return '$name, $temp Grad, $state';
  }

  @override
  String volume(String number) {
    return 'Volume $number';
  }

  @override
  String get nearlyFull => 'Fast voll';

  @override
  String freeOf(String free, String total) {
    return '$free frei von $total';
  }

  @override
  String get cpu => 'CPU';

  @override
  String get ram => 'RAM';

  @override
  String get temperature => 'Temperatur';

  @override
  String get containers => 'Container';

  @override
  String containersRunning(int count) {
    return '$count laufen';
  }

  @override
  String containersSummary(int on, int off) {
    return '$on laufen · $off gestoppt';
  }

  @override
  String get tasks => 'Aufgaben';

  @override
  String get users => 'Benutzer';

  @override
  String activeSummary(int on, int off) {
    return '$on aktiv · $off deaktiviert';
  }

  @override
  String get restart => 'Neustart';

  @override
  String get shutdown => 'Herunterfahren';

  @override
  String get smartTest => 'S.M.A.R.T.-Test';

  @override
  String restartTitle(String name) {
    return '$name neu starten?';
  }

  @override
  String get restartText =>
      'Laufende Dienste und Container werden beendet. Der Neustart dauert einige Minuten.';

  @override
  String get restartYes => 'Neu starten';

  @override
  String get restartSent =>
      'Neustart ausgelöst. Die NAS ist einige Minuten nicht erreichbar.';

  @override
  String shutdownTitle(String name) {
    return '$name herunterfahren?';
  }

  @override
  String get shutdownText =>
      'Danach lässt sie sich nur am Gerät oder per Wake on LAN wieder einschalten.';

  @override
  String get shutdownSent => 'Herunterfahren ausgelöst.';

  @override
  String get diagnosis => 'Diagnose';

  @override
  String get diagnosisText =>
      'Die letzten Antworten der NAS, zum Weitergeben bei Fehlern. Seriennummern, Netzadressen und Kennungen sind unkenntlich, vom Protokoll stehen nur drei Einträge ohne Wortlaut drin. Namen von Containern, Benutzern, Aufgaben, Freigaben und Paketen stehen im Text.';

  @override
  String get drives => 'Laufwerke';

  @override
  String drivesHealthy(int ok, int all) {
    return '$ok von $all gesund';
  }

  @override
  String drive(int slot) {
    return 'Laufwerk $slot';
  }

  @override
  String get model => 'Modell';

  @override
  String get size => 'Größe';

  @override
  String get state => 'Zustand';

  @override
  String get smartState => 'S.M.A.R.T.-Status';

  @override
  String get noDrives => 'Keine Laufwerke gemeldet';

  @override
  String get projects => 'Projekte';

  @override
  String projectsSummary(int on, int off) {
    return '$on läuft · $off gestoppt';
  }

  @override
  String projectContainers(int count) {
    return '$count Container';
  }

  @override
  String get logTime => 'Zeit';

  @override
  String get logLevel => 'Stufe';

  @override
  String get logType => 'Art';

  @override
  String get logWho => 'Von';

  @override
  String get logText => 'Meldung';

  @override
  String get levelInfo => 'Info';

  @override
  String get levelWarning => 'Warnung';

  @override
  String get levelError => 'Fehler';

  @override
  String get noSelection => 'Links etwas auswählen';

  @override
  String get stateRunning => 'Läuft';

  @override
  String get stateStopped => 'Gestoppt';

  @override
  String get start => 'Starten';

  @override
  String get stop => 'Stoppen';

  @override
  String get containerNote =>
      'Stoppen und Starten wirken sofort auf der NAS. Der Zustand wird danach neu abgefragt.';

  @override
  String get noContainerManager => 'Container Manager ist nicht installiert';

  @override
  String get noEntries => 'Keine Einträge';

  @override
  String get active => 'Aktiv';

  @override
  String get disabled => 'Deaktiviert';

  @override
  String get tasksNote =>
      'Aufgaben werden hier nur angezeigt. Ändern und Ausführen bleibt in DSM.';

  @override
  String get usersNote =>
      'Benutzer werden hier nur angezeigt. Anlegen und Ändern bleibt in DSM.';

  @override
  String get logsAll => 'Alle';

  @override
  String get logsWarnings => 'Warnungen';

  @override
  String get logsErrors => 'Fehler';

  @override
  String logsNone(String kind, int count) {
    return 'Keine $kind unter den neuesten $count';
  }

  @override
  String get errNetwork => 'Keine Verbindung';

  @override
  String get errCredentials => 'Benutzername oder Passwort ist falsch.';

  @override
  String get errAccountDisabled => 'Das Konto ist deaktiviert.';

  @override
  String get errForbidden =>
      'Dem Konto fehlt das Recht dafür. Es muss in DSM zur Gruppe der Administratoren gehören.';

  @override
  String get errOtpRequired => 'DSM verlangt einen Zwei-Faktor-Code.';

  @override
  String get errOtpEnforced =>
      'Für dieses Konto verlangt DSM die Zwei-Faktor-Anmeldung. Sie muss zuerst in DSM eingerichtet werden.';

  @override
  String get errOtpWrong => 'Der Zwei-Faktor-Code ist falsch oder abgelaufen.';

  @override
  String get errBlocked =>
      'DSM hat diese Verbindung nach zu vielen Versuchen gesperrt.';

  @override
  String get errPasswordExpired =>
      'Das Passwort ist abgelaufen und muss in DSM geändert werden.';

  @override
  String get errInvalidUrl => 'Das ist keine gültige Adresse.';

  @override
  String get errHttpsRequired => 'Außerhalb des eigenen Netzes geht nur https.';

  @override
  String get errCertificate =>
      'Das Zertifikat der NAS ist nicht vertrauenswürdig (selbst ausgestellt, abgelaufen oder für einen anderen Namen). Die App weicht nicht auf http aus.';

  @override
  String get errWrongServer =>
      'Unter dieser Adresse antwortet keine Synology NAS. Fehlt der Port (meist 5001 für https, 5000 für http)?';

  @override
  String get errNotSupported => 'Diese NAS bietet die Funktion nicht an.';

  @override
  String get errRefused =>
      'Die NAS hat den Befehl abgelehnt. Oft läuft noch eine virtuelle Maschine oder eine Aufgabe.';

  @override
  String errUnknown(String code) {
    return 'Fehler: $code';
  }

  @override
  String errUnexpected(String detail) {
    return 'Unerwartete Antwort der NAS: $detail';
  }

  @override
  String get m2 => 'Im Gerät · M.2-Steckplätze';

  @override
  String get system => 'System';

  @override
  String get serial => 'Seriennummer';

  @override
  String get dsmVersion => 'DSM';

  @override
  String get uptime => 'Laufzeit';

  @override
  String uptimeValue(int days, int hours) {
    return '$days Tage $hours Std.';
  }

  @override
  String get systemTime => 'Uhrzeit der NAS';

  @override
  String get processor => 'Prozessor';

  @override
  String get activity => 'Auslastung';

  @override
  String get cpuUser => 'Benutzer';

  @override
  String get cpuSystem => 'System';

  @override
  String get cpuOther => 'Sonstige';

  @override
  String get loadAverage => 'Last 1 · 5 · 15 min';

  @override
  String loadNow(String value) {
    return 'Last $value';
  }

  @override
  String get memory => 'Arbeitsspeicher';

  @override
  String get installed => 'Eingebaut';

  @override
  String get used => 'Belegt';

  @override
  String get memoryFree => 'Frei';

  @override
  String get memoryCached => 'Zwischenspeicher';

  @override
  String get swap => 'Auslagerung';

  @override
  String get status => 'Status';

  @override
  String get alarm => 'Alarm';

  @override
  String get alarmOff => 'aus';

  @override
  String get tempWarning => 'Temperaturwarnung';

  @override
  String get linkOn => 'verbunden';

  @override
  String get linkOff => 'getrennt';

  @override
  String get empty => 'leer';

  @override
  String bayPosition(int slot) {
    return 'Sitzt in Schacht $slot';
  }

  @override
  String emptyBay(int slot) {
    return 'Schacht $slot, leer';
  }

  @override
  String get vendor => 'Hersteller';

  @override
  String get firmware => 'Firmware';

  @override
  String get connection => 'Anschluss';

  @override
  String get location => 'Einbauort';

  @override
  String get usage => 'Verwendung';

  @override
  String get remainLife => 'Restlebensdauer';

  @override
  String get unc => 'Nicht korrigierbare Fehler';

  @override
  String get read => 'Lesen';

  @override
  String get write => 'Schreiben';

  @override
  String get notPossible => 'nicht möglich';

  @override
  String pool(int number) {
    return 'Speicherpool $number';
  }

  @override
  String get raid => 'RAID-Typ';

  @override
  String get capacity => 'Kapazität';

  @override
  String get lastScrub => 'Letzte Datenbereinigung';

  @override
  String drivesIntact(int ok, int all) {
    return '$ok von $all intakt';
  }

  @override
  String get fileSystem => 'Dateisystem';

  @override
  String get path => 'Pfad';

  @override
  String get onPool => 'Liegt auf';

  @override
  String get yes => 'ja';

  @override
  String get no => 'nein';

  @override
  String get cache => 'SSD-Cache';

  @override
  String get forVolume => 'Beschleunigt';

  @override
  String get mode => 'Modus';

  @override
  String get cacheReadWrite => 'Lesen und Schreiben';

  @override
  String get cacheReadOnly => 'Nur Lesen';

  @override
  String get hitRate => 'Trefferquote';

  @override
  String get hitRateWrite => 'Trefferquote Schreiben';

  @override
  String get image => 'Image';

  @override
  String get selfCheck => 'Selbstprüfung';

  @override
  String get started => 'Gestartet';

  @override
  String get project => 'Projekt';

  @override
  String get command => 'Befehl';

  @override
  String nextRun(String when) {
    return 'Nächster Lauf: $when';
  }

  @override
  String get atBoot => 'beim Hochfahren';

  @override
  String logsScope(int shown, int total) {
    return 'Geladen: die neuesten $shown von $total Einträgen';
  }

  @override
  String get explore => 'Weitere Angaben abfragen';

  @override
  String get exploreText =>
      'Fragt die NAS nur lesend nach Dingen, die die App noch nicht zeigt (Netzwerk, Dienste, S.M.A.R.T., Sicherungen) und hängt die Antworten an die Diagnose an. Das dauert bis zu einer halben Minute; bitte erst kopieren, wenn „Fertig“ erscheint.';

  @override
  String get exploreDone =>
      'Fertig. Die Antworten stehen jetzt in der Diagnose.';

  @override
  String get volumeEncrypted => 'Verschlüsselt';

  @override
  String get cpuType => 'Typ';

  @override
  String get cores => 'Kerne';

  @override
  String get clock => 'Takt';

  @override
  String get firmwareDate => 'Firmware vom';

  @override
  String get timeZone => 'Zeitzone';

  @override
  String get ntpServer => 'Zeitserver';

  @override
  String cardSlot(String slot) {
    return 'Steckplatz $slot';
  }

  @override
  String get usbDevices => 'USB-Geräte';

  @override
  String get operation => 'Betrieb';

  @override
  String get systemState => 'System';

  @override
  String get crashed => 'abgestürzt';

  @override
  String get updateReady => 'Update geladen';

  @override
  String get fan => 'Lüfter';

  @override
  String get fanCool => 'Kühlmodus';

  @override
  String get fanQuiet => 'Leiser Modus';

  @override
  String get fanFull => 'Volle Drehzahl';

  @override
  String get ups => 'USV';

  @override
  String get upsOff => 'nicht eingerichtet';

  @override
  String get upsDisconnected => 'nicht verbunden';

  @override
  String get externalDrives => 'Externe Datenträger';

  @override
  String externalCount(int usb, int esata) {
    return 'USB $usb · eSATA $esata';
  }

  @override
  String exploreProgress(int done, int total) {
    return '$done von $total Abrufen …';
  }

  @override
  String get stateTile => 'Zustand';

  @override
  String get history => 'Verlauf';

  @override
  String get historySinceOpen => 'seit dem Öffnen';

  @override
  String get historyQuarter => 'letzte 15 min';

  @override
  String cpuPeak(int now, int peak) {
    return '$now % · Spitze $peak %';
  }

  @override
  String ramOf(int percent, String size) {
    return '$percent % von $size';
  }

  @override
  String get networkDown => 'Netzwerk ↓';

  @override
  String get messages => 'Meldungen';

  @override
  String messagesSummary(int errors, int warnings) {
    String _temp0 = intl.Intl.pluralLogic(
      errors,
      locale: localeName,
      other: '$errors Fehler · ',
      one: '1 Fehler · ',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      warnings,
      locale: localeName,
      other: '$warnings Warnungen',
      one: '1 Warnung',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get messagesNone => 'keine Warnungen';

  @override
  String get securityTitle => 'System und Sicherheit';

  @override
  String get dsmUpdate => 'DSM-Update';

  @override
  String get updateAvailable => 'verfügbar';

  @override
  String get updateNone => 'keins verfügbar';

  @override
  String get securityAdvisor => 'Sicherheitsberater';

  @override
  String get scanSafe => 'sicher';

  @override
  String get scanRisk => 'Risiko gefunden';

  @override
  String get scanOutOfDate => 'veraltet';

  @override
  String get certificate => 'Zertifikat';

  @override
  String certValidTill(String date) {
    return 'gültig bis $date';
  }

  @override
  String get certExpired => 'abgelaufen';

  @override
  String get certBroken => 'fehlerhaft';

  @override
  String get ddnsOk => 'verbunden';

  @override
  String get ddnsFailed => 'Fehler bei der Aktualisierung';

  @override
  String get notSetUp => 'nicht eingerichtet';

  @override
  String get switchedOn => 'ein';

  @override
  String get switchedOff => 'aus';

  @override
  String get packages => 'Pakete';

  @override
  String get shares => 'Freigaben';

  @override
  String get connections => 'Gerade angemeldet';

  @override
  String connectedSince(String time) {
    return 'seit $time';
  }

  @override
  String problemWhere(String what) {
    return 'Problem · $what';
  }

  @override
  String get unavailable => 'nicht abrufbar';

  @override
  String get smartTitle => 'S.M.A.R.T.';

  @override
  String get powerOnHours => 'Betriebsstunden';

  @override
  String hoursValue(String hours) {
    return '$hours h';
  }

  @override
  String get lastTest => 'Letzter Test';

  @override
  String get noTestYet => 'noch keiner';

  @override
  String get testPassed => 'In Ordnung';

  @override
  String get testRunning => 'Test läuft';

  @override
  String testRemain(int percent) {
    return 'Test läuft · noch $percent %';
  }

  @override
  String get startQuickTest => 'Schnelltest starten';

  @override
  String quickTestTitle(String name) {
    return 'Schnelltest an $name starten?';
  }

  @override
  String get quickTestText =>
      'Das Laufwerk prüft sich etwa eine Minute lang selbst. Daten bleiben unverändert, die NAS läuft normal weiter.';

  @override
  String get quickTestYes => 'Starten';

  @override
  String get quickTestStarted => 'Schnelltest gestartet';

  @override
  String get smartValues => 'Einzelwerte';

  @override
  String showAllValues(int count) {
    return 'Alle $count Werte zeigen';
  }

  @override
  String get showLess => 'Weniger zeigen';

  @override
  String packagesState(int running, int stopped) {
    return '$running laufen · $stopped gestoppt';
  }

  @override
  String get packageUpdates => 'Paket-Updates';

  @override
  String packageUpdatesAvailable(int count) {
    return '$count verfügbar';
  }

  @override
  String get packagesNote =>
      'Pakete werden hier nur angezeigt. Installieren, Aktualisieren und Starten bleibt im Paket-Zentrum.';

  @override
  String packageUpdateTo(String version) {
    return 'Update auf $version';
  }

  @override
  String packageUpdatesShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Updates',
      one: '1 Update',
    );
    return '$_temp0';
  }
}
