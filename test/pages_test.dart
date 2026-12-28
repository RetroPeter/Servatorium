import 'dart:io';

import 'package:servatorium/core/api.dart';
import 'package:servatorium/core/models.dart';
import 'package:servatorium/core/repository.dart';
import 'package:servatorium/core/scope.dart';
import 'package:servatorium/core/session.dart';
import 'package:servatorium/data/nas.dart';
import 'package:servatorium/l10n/app_localizations.dart';
import 'package:servatorium/main.dart';
import 'package:servatorium/pages/overview_page.dart';
import 'package:servatorium/pages/shell.dart';
import 'package:servatorium/pages/storage_page.dart';
import 'package:servatorium/theme/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Eine NAS wie das DS2419+: 12 Schächte (einer leer, ein Laufwerk auffällig), zwei SSDs auf einer
/// Steckkarte, ein fast volles Volume. Alle Namen und Werte sind erfunden.
class _FakeRepository extends Repository {
  _FakeRepository() : super(Api('http://127.0.0.1:1'));

  final running = {'fotos_server': true, 'fotos_datenbank': true, 'paperless-ngx-webserver': false};

  @override
  Future<DeviceInfo> device() async => const DeviceInfo(
    model: 'DS2419+',
    version: 'DSM 7.4.1-90080 Update 2',
    uptime: 2917142,
    temperature: 55,
    serial: '2030ABC123456',
    ram: 32768,
    time: 'Thu Dec 24 18:53:59 2026',
  );

  @override
  Future<Utilization> utilization() async => Utilization(
    cpu: 8,
    cpuUser: 1,
    cpuSystem: 5,
    cpuOther: 2,
    load: const [1.55, 0.83, 0.67],
    memory: 16,
    swap: 61,
    memorySize: 34359738368,
    memoryFree: 792727552,
    memoryCached: 27118878720,
    rx: 4661672,
    tx: 107565,
    ports: const [
      Port(name: 'eth0', rx: 4661672, tx: 107565),
      Port(name: 'eth1', rx: 0, tx: 0),
      Port(name: 'eth2', rx: 0, tx: 0),
      Port(name: 'eth3', rx: 0, tx: 0),
    ],
    disks: {for (var i = 1; i <= 12; i++) 'sd$i': DiskLoad(read: 1677721, write: 3516825, utilization: 20 + i % 7)},
  );

  @override
  Future<Storage> storage() async => Storage(
    bays: 12,
    volumes: const [
      Volume(
        id: 'volume_1',
        status: 'normal',
        total: 115154875318272,
        used: 109237128527872,
        fs: 'btrfs',
        raid: 'RAID 6',
        path: '/volume1',
        pool: 'reuse_1',
      ),
    ],
    pools: [
      Pool(
        id: 'reuse_1',
        number: 1,
        status: 'normal',
        raid: 'RAID 6',
        total: 119952995123200,
        disks: 12,
        healthyDisks: 11,
        lastScrub: DateTime(2026, 11, 7, 14, 27),
      ),
    ],
    caches: const [
      Cache(
        id: 'alloc_cache_1_1',
        status: 'normal',
        raid: 'RAID 1',
        mode: 'write',
        volume: 'volume_1',
        total: 999653638144,
        occupied: 2894659584,
        hitRate: 94,
        hitRateWrite: 99,
      ),
    ],
    disks: [
      // Die Nummern der Steckkarten zählen neu ab 1, wie bei der echten NAS
      for (final (slot, id) in [(2, 'nvme0n1'), (1, 'nvme1n1')])
        Disk(
          id: id,
          name: 'Cache-Gerät 1-$slot',
          slot: slot,
          model: 'CT1000P310SSD8',
          status: 'normal',
          smartStatus: 'normal',
          temp: 40,
          size: 1000204886016,
          m2: true,
          vendor: 'Crucial',
          firmware: 'VACR001',
          type: 'M.2 NVMe',
          location: 'DS2419+, PCIe 1, M.2 slot',
          serial: '2345E0000000',
          usedBy: 'shared_cache_1',
          remainLife: 92,
        ),
      for (var i = 1; i <= 12; i++)
        if (i != 4)
          Disk(
            id: 'sd$i',
            name: 'Laufwerk $i',
            slot: i,
            model: 'ST12000NT001-3LX101',
            status: 'normal',
            smartStatus: i == 9 ? 'abnormal' : 'normal',
            temp: 33 + i % 3,
            size: 12000138625024,
            vendor: 'Seagate',
            firmware: 'EN01',
            type: 'SATA',
            location: 'DS2419+',
            serial: 'ZR50000$i',
            usedBy: 'reuse_1',
            unc: 0,
            smartSupported: true,
          ),
    ],
  );

  @override
  Future<List<NasContainer>> containers() async => [
    for (final c in running.entries)
      NasContainer(
        name: c.key,
        running: c.value,
        image: 'example.org/fotos/${c.key}:release',
        upStatus: c.value ? 'Up 3 weeks (healthy)' : 'Exited (0) 2 days ago',
        health: c.value ? 'healthy' : '',
        command: 'tini -- /bin/bash -c start.sh',
        project: 'fotos',
        address: '192.168.48.5',
        started: DateTime(2026, 11, 28, 21, 8),
      ),
  ];

  @override
  Future<void> setContainer(String name, {required bool run}) async => running[name] = run;

  @override
  Future<List<Task>> tasks() async => const [
    Task(
      name: 'Temp Dateien entfernen',
      enabled: true,
      action: 'Ausführen: #!/bin/sh find /volume1/ -type f -delete',
      next: '2026-12-25 06:00',
      owner: 'peter',
    ),
    Task(
      name: 'Dienst nach dem Start',
      enabled: false,
      action: 'Benutzerdefiniertes Skript',
      next: 'bootup',
      owner: 'root',
    ),
  ];

  @override
  Future<List<User>> users() async => const [
    User(name: 'peter', active: true, description: 'Verwalter'),
    User(name: 'guest', active: false, description: 'Guest'),
  ];

  @override
  Future<Logs> logs() async => const Logs(
    total: 1387,
    entries: [
      LogEntry(
        time: '2026/12/24 09:12:44',
        text: 'Cleared [peter] all notifications successfully.',
        level: LogLevel.info,
        who: 'peter',
        type: 'System',
      ),
      LogEntry(
        time: '2026/12/24 03:00:02',
        text: 'Volume 1 hat weniger als 10 % freien Speicherplatz, bitte bald Platz schaffen oder erweitern.',
        level: LogLevel.warning,
        who: 'SYSTEM',
        type: 'System',
      ),
    ],
  );

  @override
  Future<SystemInfo> system() async => const SystemInfo(
    cpu: 'INTEL Atom C3538',
    cores: 4,
    clock: 2099,
    firmwareDate: '2026/11/20',
    time: '2026-12-24 20:04:19',
    timeZone: '(GMT+01:00) Amsterdam, Berlin, Rome, Stockholm, Vienna',
    ntpServer: 'time.example.org',
    cards: [(slot: '1', name: 'M2D20')],
    usb: ['Genesys Logic, Inc. 4-port hub'],
  );

  @override
  Future<SystemStatus> status() async => const SystemStatus();

  @override
  Future<String> fanMode() async => 'coolfan';

  @override
  Future<Ups> ups() async => const Ups(enabled: false, status: 'usb_ups_status_unknown');

  @override
  Future<External> external() async => (usb: 1, esata: 0);

  @override
  Future<List<Project>> projects() async => const [
    Project(name: 'fotos', running: true, containers: 2, path: '/docker/fotos'),
    Project(name: 'rezepte', running: false, path: '/docker/rezepte'),
  ];

  @override
  Future<List<Link>> links() async => const [
    Link(name: 'eth0', connected: true, speed: 1000),
    Link(name: 'eth1', connected: false, speed: -1),
    Link(name: 'eth2', connected: false, speed: -1),
    Link(name: 'eth3', connected: false, speed: -1),
    Link(name: 'pppoe', connected: false),
  ];

  /// Nach dem Start meldet die erste Abfrage den laufenden Test, die nächste das Ergebnis
  int smartPolls = -1;

  @override
  Future<SmartHealth> smartHealth(Disk d) async => const SmartHealth(
    powerOnHours: 13197,
    status: 'normal',
    attributes: [
      SmartAttribute(id: '1', name: 'Raw_Read_Error_Rate', raw: '17948158'),
      SmartAttribute(id: '5', name: 'Reallocated_Sector_Ct', raw: '0'),
      SmartAttribute(id: '197', name: 'Current_Pending_Sector', raw: '0'),
    ],
  );

  @override
  Future<SmartTest> smartTest(Disk d) async => switch (smartPolls < 0 ? -1 : smartPolls++) {
    -1 => const SmartTest(running: false, lastResult: 'completed', lastTime: '2026/12/25 21:40:01'),
    0 => const SmartTest(running: true, remain: 90),
    _ => const SmartTest(running: false, lastResult: 'completed', lastTime: '2026/12/25 21:50:00'),
  };

  @override
  Future<void> startSmartTest(Disk d) async => smartPolls = 0;

  @override
  Future<bool> updateAvailable() async => false;

  @override
  Future<SecurityScan> security() async => const SecurityScan(status: 'safe');

  @override
  Future<List<Certificate>> certificates() async => [
    Certificate(name: 'Synology DDNS Certificate', validTill: DateTime.utc(2027, 3, 18, 18, 36, 50), isDefault: true),
  ];

  @override
  Future<List<DdnsRecord>> ddns() async => const [DdnsRecord(provider: 'Synology', ok: true)];

  @override
  Future<bool> quickConnect() async => false;

  @override
  Future<int> shares() async => 13;

  @override
  Future<List<Package>> packages() async => const [
    Package(id: 'ContainerManager', name: 'Container Manager', version: '24.0.2-1707', running: true),
    Package(id: 'HyperBackup', name: 'Hyper Backup', version: '4.3.0-4324', running: true),
    Package(id: 'ActiveBackup', name: 'Active Backup for Business', version: '3.2.3-25557'),
  ];

  @override
  Future<Map<String, String>> offeredPackages() async => {'HyperBackup': '4.3.1-4400', 'ActiveBackup': '3.2.3-25557'};

  @override
  Future<List<Connection>> connections() async => const [
    Connection(who: 'Peter', kind: 'DiskStation Manager', since: '2026/12/24 17:49:05'),
    Connection(who: 'app', kind: 'HTTP/HTTPS', since: '2026/12/24 21:02:11'),
  ];

  @override
  Future<Map<String, Object>> explore(void Function(int done, int total) onStep) async {
    onStep(1, 1);
    return {'SYNO.Backup.Task.list': ApiException('not_supported')};
  }
}

Future<void> _loadFonts() async {
  final icons = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  for (final (family, files) in [
    ('IBM Plex Sans', ['Sans-Regular', 'Sans-Medium', 'Sans-SemiBold'].map((f) => 'assets/fonts/IBMPlex$f.ttf')),
    ('IBM Plex Mono', ['assets/fonts/IBMPlexMono-Medium.ttf']),
    if (File(icons).existsSync()) ('MaterialIcons', [icons]),
  ]) {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(File(f).readAsBytes().then((b) => ByteData.sublistView(b)));
    }
    await loader.load();
  }
}

/// Mit BILDER=1 und --update-goldens legt der Test Bilder der Seiten ab, zum Ansehen
final _pictures = Platform.environment['BILDER'] == '1';

void main() {
  setUpAll(_loadFonts);

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: name);
    if (_pictures) await expectLater(find.byType(MaterialApp), matchesGoldenFile('bilder/$name.png'));
  }

  Future<Session> start(WidgetTester tester, {Size size = const Size(390, 844)}) async {
    tester.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    return Session.load();
  }

  /// Öffnet die Test-NAS im Rahmen mit den vier Bereichen
  Future<void> open(WidgetTester tester, Size size) async {
    final session = await start(tester, size: size);
    final nas = Nas(
      const Server(id: '1', name: 'DS2419+', url: 'http://192.168.178.30:5000', account: 'app'),
      _FakeRepository(),
    );
    addTearDown(nas.dispose);
    await nas.refresh();
    await tester.pumpWidget(
      AppScope(
        session: session,
        child: MaterialApp(
          theme: buildTheme(),
          debugShowCheckedModeBanner: false,
          locale: const Locale('de'),
          supportedLocales: L.supportedLocales,
          localizationsDelegates: [L.delegate, ...GlobalMaterialLocalizations.delegates],
          home: Shell(nas: nas),
        ),
      ),
    );
  }

  testWidgets('Liste der Server und Verbinden', (tester) async {
    await tester.pumpWidget(ServatoriumApp(session: await start(tester)));
    await shot(tester, '1-server-leer');
    expect(find.text('Noch keine NAS eingerichtet'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add).first);
    await shot(tester, '2-verbinden');
    expect(find.text('Prüfen und verbinden'), findsOneWidget);
    expect(find.text('Gespeichert wird erst nach erfolgreicher Anmeldung'), findsOneWidget);
    // Das Symbol kommt als Bild aus den Assets; fehlte die Datei, schlüge der Test mit einem Ladefehler fehl
    await tester.runAsync(
      () => precacheImage(const AssetImage('assets/icon/app_icon.png'), tester.element(find.byType(Image))),
    );
  });

  for (final (label, size) in [('telefon', Size(390, 844)), ('schmal', Size(320, 640))]) {
    testWidgets('Alle Bereiche der geöffneten NAS ($label)', (tester) async {
      await open(tester, size);
      await shot(tester, '$label-3-geraet');
      expect(find.text('Betrieb · seit 33 Tagen'), findsOneWidget);
      expect(find.text('94,9 %'), findsOneWidget);
      // Die Front: Leuchten oben, zwölf Träger, darunter die Steckkarten und der Anschluss mit Verbindung
      Finder spoken(String label) => find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label);
      expect(spoken('Status: Problem'), findsOneWidget);
      expect(spoken('Alarm: aus'), findsOneWidget);
      expect(spoken('LAN 1, verbunden'), findsOneWidget);
      expect(spoken('LAN 4, getrennt'), findsOneWidget);
      expect(find.text('leer'), findsOneWidget);
      expect(find.text('LAN 1 · 1000 Mbit/s'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Neustart'), 200, scrollable: find.byType(Scrollable).first);
      await shot(tester, '$label-4-geraet-unten');
      await tester.tap(find.text('Neustart'));
      await shot(tester, '$label-5-neustart');
      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Aufgaben'));
      await shot(tester, '$label-6-aufgaben');
      expect(find.text('1 aktiv · 1 deaktiviert'), findsOneWidget);
      expect(find.textContaining('Nächster Lauf: beim Hochfahren · root'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.text('System'));
      await shot(tester, '$label-6b-system');
      expect(find.text('33 Tage 18 Std.'), findsOneWidget);
      expect(find.text('1,55 · 0,83 · 0,67'), findsOneWidget);
      expect(find.text('32 GB'), findsOneWidget);
      expect(find.text('INTEL Atom C3538'), findsOneWidget);
      expect(find.text('2,10 GHz'), findsOneWidget);
      expect(find.text('2026-12-24 20:04:19'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Externe Datenträger'), 300, scrollable: find.byType(Scrollable).first);
      await shot(tester, '$label-6c-system-unten');
      expect(find.text('Kühlmodus'), findsOneWidget);
      expect(find.text('nicht eingerichtet'), findsOneWidget);
      expect(find.text('USB 1 · eSATA 0'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Ein Träger führt zum Laufwerk: in den Bereich „Speicher“ und darauf die Seite des Laufwerks
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
      await tester.pumpAndSettle();
      await tester.tap(find.text('9'));
      await shot(tester, '$label-7-laufwerk');
      expect(find.text('Laufwerk 9'), findsOneWidget);
      expect(find.text('abnormal'), findsOneWidget);
      expect(find.text('Speicherpool 1'), findsOneWidget);
      expect(spoken('Sitzt in Schacht 9'), findsOneWidget);
      await tester.tap(find.byType(BackButton));

      // Dahinter liegt die Liste aller Laufwerke, ohne Gerätebild
      await shot(tester, '$label-7a-speicher');
      expect(find.byType(StoragePage), findsOneWidget);
      expect(find.text('12 von 13 gesund'), findsOneWidget);
      expect(find.text('Status'), findsNothing);
      await tester.ensureVisible(find.text('Cache-Gerät 1-2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cache-Gerät 1-2'));
      await shot(tester, '$label-7b-steckkarte');
      expect(find.text('CT1000P310SSD8'), findsOneWidget);
      expect(find.text('92 %'), findsOneWidget);
      // Eine Steckkarte sitzt nicht vorn: kein Abbild der Front
      expect(spoken('Sitzt in Schacht 2'), findsNothing);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('SSD-Cache').last, 300, scrollable: find.byType(Scrollable).first);
      await shot(tester, '$label-7c-speicher-unten');
      expect(find.text('11 von 12 intakt'), findsOneWidget);
      expect(find.text('Lesen und Schreiben'), findsOneWidget);

      await tester.tap(find.text('Dienste'));
      await shot(tester, '$label-8-dienste');
      expect(find.text('2 laufen · 1 gestoppt'), findsOneWidget);
      await tester.tap(find.text('Starten'));
      await tester.pumpAndSettle();
      expect(find.text('3 laufen · 0 gestoppt'), findsOneWidget);
      await tester.tap(find.text('fotos_server'));
      await shot(tester, '$label-8b-container');
      expect(find.text('28.11.2026 21:08'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Protokolle'));
      await shot(tester, '$label-9-protokolle');
      await tester.tap(find.text('Fehler'));
      await shot(tester, '$label-10-protokolle-fehler');
      expect(find.text('Keine Fehler unter den neuesten 2'), findsOneWidget);
      expect(find.text('Geladen: die neuesten 2 von 1387 Einträgen'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.bug_report_outlined));
      await shot(tester, '$label-11-diagnose');
      await tester.tap(find.text('Weitere Angaben abfragen'));
      await tester.pumpAndSettle();
      expect(find.textContaining('SYNO.Backup.Task.list'), findsOneWidget);
    });
  }

  testWidgets('Zurück geht einen Schritt: vom Laufwerk zur Liste, von dort zum Gerät', (tester) async {
    await open(tester, const Size(320, 640));
    Future<void> back() async {
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }

    // Vom Gerätebild aus
    await tester.tap(find.text('9'));
    await tester.pumpAndSettle();
    expect(find.text('Laufwerk 9'), findsOneWidget);
    expect(find.byType(StoragePage), findsNothing);
    await back();
    expect(find.byType(StoragePage), findsOneWidget);
    await back();
    expect(find.byType(OverviewPage), findsOneWidget);

    // Aus der Liste heraus
    await tester.tap(find.text('Speicher'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Laufwerk 5'));
    await tester.pumpAndSettle();
    expect(find.byType(StoragePage), findsNothing);
    await back();
    expect(find.byType(StoragePage), findsOneWidget);
    await back();
    expect(find.byType(OverviewPage), findsOneWidget);
  });

  testWidgets('Tablet quer: Leiste links, Seiten in Spalten, Einzelheiten rechts statt auf eigener Seite', (
    tester,
  ) async {
    // iPad Pro 12,9"
    await open(tester, const Size(1366, 1024));
    Finder spoken(String label) => find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label);
    await shot(tester, 'quer-1-geraet');
    // Kopfzeile und Kachel „Zustand“ nennen das Problem, die Kachel auch, wo es liegt
    expect(find.text('Problem'), findsNWidgets(2));
    expect(find.text('Laufwerk 9'), findsOneWidget);
    // Die Startseite zeigt die Einträge selbst: Container, Aufgaben, Benutzer
    expect(find.text('Temp Dateien entfernen'), findsOneWidget);
    expect(find.text('peter'), findsOneWidget);
    expect(find.text('Gestoppt'), findsOneWidget);
    expect(find.text('Projekte: 1 läuft · 1 gestoppt'), findsOneWidget);
    // Meldungen: nur die Warnung, die Info darüber nicht
    expect(find.text('1 Warnung'), findsOneWidget);
    expect(find.textContaining('weniger als 10 %'), findsOneWidget);
    expect(find.textContaining('Cleared'), findsNothing);
    // System und Sicherheit
    expect(find.text('keins verfügbar'), findsOneWidget);
    expect(find.text('sicher'), findsOneWidget);
    expect(find.text('gültig bis 18.03.2027'), findsOneWidget);
    expect(find.text('1 verfügbar'), findsOneWidget);
    expect(find.text('1 Update'), findsOneWidget);
    expect(find.text('13'), findsOneWidget);
    // Wer angemeldet ist
    expect(find.text('Peter'), findsOneWidget);
    expect(find.text('seit 24.12. 17:49'), findsOneWidget);

    // Ein Träger führt zum Laufwerk rechts neben der Liste, ohne neue Seite
    await tester.tap(find.text('9'));
    await shot(tester, 'quer-2-speicher');
    expect(find.byType(StoragePage), findsOneWidget);
    expect(spoken('Sitzt in Schacht 9'), findsOneWidget);
    await tester.tap(find.text('Laufwerk 5'));
    await tester.pumpAndSettle();
    expect(spoken('Sitzt in Schacht 5'), findsOneWidget);

    await tester.tap(find.text('Dienste'));
    await shot(tester, 'quer-3-dienste');
    expect(find.text('2 Container'), findsOneWidget);

    await tester.tap(find.text('Protokolle'));
    await shot(tester, 'quer-4-protokolle');
    expect(find.text('MELDUNG'), findsOneWidget);

    // Zurück geht wie auf dem Telefon einen Bereich zurück
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('2 Container'), findsOneWidget);
  });

  testWidgets('Tablet hoch: Leiste links, Front neben Belegung und Verlauf, Protokoll ohne eigene Spalten', (
    tester,
  ) async {
    await open(tester, const Size(1024, 1366));
    Finder spoken(String label) => find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label);
    await shot(tester, 'hoch-1-geraet');
    expect(find.text('VERLAUF'), findsOneWidget);
    expect(find.text('seit dem Öffnen'), findsOneWidget);
    expect(find.text('94,9 %'), findsOneWidget);
    expect(find.text('MELDUNGEN'), findsOneWidget);
    expect(find.text('SYSTEM UND SICHERHEIT'), findsOneWidget);
    // Hochkant ohne Kennzahlenband: der Zustand steht nur in der Kopfzeile
    expect(find.text('Problem'), findsOneWidget);

    await tester.tap(find.text('9'));
    await shot(tester, 'hoch-2-speicher');
    expect(find.byType(StoragePage), findsOneWidget);
    expect(spoken('Sitzt in Schacht 9'), findsOneWidget);

    await tester.tap(find.text('Dienste'));
    await shot(tester, 'hoch-3-dienste');
    expect(find.text('2 Container'), findsOneWidget);

    await tester.tap(find.text('Protokolle'));
    await shot(tester, 'hoch-4-protokolle');
    expect(find.text('MELDUNG · ART · VON'), findsOneWidget);
    expect(find.text('System · SYSTEM'), findsOneWidget);
  });

  testWidgets('Ein quer gehaltenes Telefon bleibt beim Telefonaufbau', (tester) async {
    await open(tester, const Size(844, 390));
    expect(find.text('Gerät'), findsOneWidget);
    expect(find.text('VERLAUF'), findsNothing);
  });

  // Telefon und Tablet haben dieselben Funktionen; diese Tests laufen deshalb auf allen dreien gleich
  for (final (label, size) in [
    ('Telefon', Size(390, 844)),
    ('Tablet hoch', Size(1024, 1366)),
    ('Tablet quer', Size(1366, 1024)),
  ]) {
    Future<void> reach(WidgetTester tester, String text) async {
      await tester.scrollUntilVisible(find.text(text), 200, scrollable: find.byType(Scrollable).first);
      // Nicht unter der Leiste unten stehen lassen
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -120));
      await tester.pumpAndSettle();
    }

    testWidgets('Startseite: Meldungen, System und Sicherheit, Anmeldungen ($label)', (tester) async {
      await open(tester, size);
      await reach(tester, 'MELDUNGEN');
      expect(find.textContaining('weniger als 10 %', skipOffstage: false), findsOneWidget);
      await reach(tester, 'sicher');
      expect(find.text('keins verfügbar'), findsOneWidget);
      expect(find.text('gültig bis 18.03.2027'), findsOneWidget);
      expect(find.text('1 verfügbar'), findsOneWidget);
      await reach(tester, 'Peter');
      expect(find.text('seit 24.12. 17:49'), findsOneWidget);
    });

    testWidgets('Pakete: Zustand und angebotenes Update ($label)', (tester) async {
      await open(tester, size);
      await reach(tester, 'Pakete');
      expect(find.text('1 Update'), findsOneWidget);
      await tester.tap(find.text('Pakete'));
      await tester.pumpAndSettle();
      await shot(tester, 'pakete-$label');
      expect(find.text('2 laufen · 1 gestoppt'), findsOneWidget);
      expect(find.text('4.3.0-4324 · Update auf 4.3.1-4400'), findsOneWidget);
      expect(find.text('Gestoppt'), findsOneWidget);
      // Alphabetisch: Active Backup vor Container Manager vor Hyper Backup
      final y = [
        for (final n in ['Active Backup for Business', 'Container Manager', 'Hyper Backup'])
          tester.getTopLeft(find.text(n)).dy,
      ];
      expect(y, orderedEquals([...y]..sort()));
    });

    testWidgets('Dienste: Container und Projekte ($label)', (tester) async {
      await open(tester, size);
      await tester.tap(find.text('Dienste'));
      await tester.pumpAndSettle();
      await reach(tester, 'rezepte');
      expect(find.text('PROJEKTE'), findsOneWidget);
      expect(find.text('2 Container'), findsOneWidget);
    });

    testWidgets('S.M.A.R.T.: Werte, Schnelltest mit Rückfrage, Fortschritt und Ergebnis ($label)', (tester) async {
      await open(tester, size);
      await tester.tap(find.text('Speicher'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Laufwerk 3'));
      await tester.pumpAndSettle();
      await reach(tester, 'Schnelltest starten');
      await shot(tester, 'smart-1-$label');
      expect(find.text('13.197 h'), findsOneWidget);
      expect(find.text('In Ordnung · 2026/12/25 21:40:01'), findsOneWidget);
      // Wichtige Werte stehen gleich da, die übrigen erst auf Wunsch
      expect(find.text('Reallocated Sector Ct'), findsOneWidget);
      expect(find.text('Raw Read Error Rate'), findsNothing);
      await tester.ensureVisible(find.text('Alle 3 Werte zeigen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Alle 3 Werte zeigen'));
      await tester.pumpAndSettle();
      expect(find.text('Raw Read Error Rate'), findsOneWidget);

      await tester.ensureVisible(find.text('Schnelltest starten'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Schnelltest starten'));
      await tester.pumpAndSettle();
      expect(find.text('Schnelltest an Laufwerk 3 starten?'), findsOneWidget);
      await tester.tap(find.text('Starten'));
      await tester.pumpAndSettle();
      expect(find.text('Test läuft'), findsOneWidget);
      // Erste Abfrage: der Rest; zweite: das Ergebnis, danach fragt die App nicht weiter
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      await shot(tester, 'smart-2-$label');
      expect(find.text('Test läuft · noch 90 %'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('In Ordnung · 2026/12/25 21:50:00'), findsOneWidget);
    });
  }
}
