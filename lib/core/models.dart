import 'dart:math' as math;

import 'api.dart' show Json;

export 'api.dart' show Json;

// DSM schickt Zahlen mal als Zahl, mal als Text
int _int(Object? v) => switch (v) {
  num n => n.toInt(),
  String s => int.tryParse(s.trim()) ?? 0,
  _ => 0,
};

String _text(Object? v) => v == null ? '' : '$v'.trim();

Map _map(Object? v) => v is Map ? v : const {};

/// Sekunden seit 1970; 0 heißt bei DSM „nie“
DateTime? _time(Object? v) => _int(v) <= 0 ? null : DateTime.fromMillisecondsSinceEpoch(_int(v) * 1000);

/// „raid_6“ → „RAID 6“
String _raid(Object? v) => _text(v).replaceAll('_', ' ').toUpperCase();

/// DSM meldet „weiß ich nicht“ als -1
int? _known(Object? v) => v == null || _int(v) < 0 ? null : _int(v);

/// Die Einträge einer Liste in einer DSM-Antwort; fehlt sie, ist sie leer.
List<Json> jsonList(Object? v) => [
  if (v is List)
    for (final e in v)
      if (e is Map) Json.from(e),
];

/// Eine gespeicherte NAS. Passwort und Gerätekennung liegen getrennt im geschützten Speicher.
class Server {
  const Server({required this.id, required this.name, required this.url, required this.account});

  final String id;
  final String name;
  final String url;
  final String account;

  /// „192.168.178.30:5000“
  String get host => Uri.tryParse(url)?.authority ?? url;
  bool get encrypted => url.startsWith('https://');

  factory Server.fromJson(Json j) =>
      Server(id: _text(j['id']), name: _text(j['name']), url: _text(j['url']), account: _text(j['account']));

  Json toJson() => {'id': id, 'name': name, 'url': url, 'account': account};
}

/// Angaben zum Gerät (SYNO.DSM.Info)
class DeviceInfo {
  const DeviceInfo({
    required this.model,
    required this.version,
    required this.uptime,
    this.temperature,
    this.temperatureWarn = false,
    this.serial = '',
    this.ram = 0,
    this.time = '',
  });

  final String model;
  final String version;

  /// Laufzeit in Sekunden
  final int uptime;
  final int? temperature;

  /// Die NAS meldet eine zu hohe Temperatur
  final bool temperatureWarn;
  final String serial;

  /// Eingebauter Arbeitsspeicher in MB
  final int ram;

  /// Uhrzeit der NAS, wie sie sie meldet
  final String time;

  factory DeviceInfo.fromJson(Json j) => DeviceInfo(
    model: _text(j['model']),
    version: _text(j['version_string']),
    uptime: _int(j['uptime']),
    temperature: j['temperature'] == null ? null : _int(j['temperature']),
    temperatureWarn: j['temperature_warn'] == true,
    serial: _text(j['serial']),
    ram: _int(j['ram']),
    time: _text(j['time']),
  );
}

/// Ausstattung und Einstellungen des Geräts (SYNO.Core.System)
class SystemInfo {
  const SystemInfo({
    this.cpu = '',
    this.cores = 0,
    this.clock = 0,
    this.firmwareDate = '',
    this.time = '',
    this.timeZone = '',
    this.ntpServer = '',
    this.cards = const [],
    this.usb = const [],
  });

  /// „INTEL Atom C3538“
  final String cpu;
  final int cores;

  /// Takt in MHz
  final int clock;
  final String firmwareDate;

  /// Uhrzeit der NAS („2026-12-24 20:04:19“) und ihre Zeitzone
  final String time;
  final String timeZone;

  /// Zeitserver; leer, wenn die NAS ihre Uhr nicht abgleicht
  final String ntpServer;

  /// Belegte Steckplätze für Erweiterungskarten
  final List<({String slot, String name})> cards;

  /// Angeschlossene USB-Geräte („Genesys Logic, Inc. 4-port hub“)
  final List<String> usb;

  factory SystemInfo.fromJson(Json j) => SystemInfo(
    cpu: [j['cpu_vendor'], j['cpu_family'], j['cpu_series']].map(_text).where((t) => t.isNotEmpty).join(' '),
    cores: _int(j['cpu_cores']),
    clock: _int(j['cpu_clock_speed']),
    firmwareDate: _text(j['firmware_date']),
    time: _text(j['time']),
    timeZone: _text(j['time_zone_desc'] ?? j['time_zone']),
    ntpServer: j['enabled_ntp'] == false ? '' : _text(j['ntp_server']),
    cards: [
      for (final c in jsonList(j['external_pci_slot_info']))
        if (c['Occupied'] == 'yes') (slot: _text(c['slot']), name: _text(c['cardName'])),
    ],
    usb: [for (final u in jsonList(j['usb_dev'])) '${_text(u['producer'])} ${_text(u['product'])}'.trim()],
  );
}

/// Grundzustand des Systems (SYNO.Core.System.Status)
class SystemStatus {
  const SystemStatus({this.crashed = false, this.upgradeReady = false});

  final bool crashed;

  /// Ein DSM-Update ist geladen und wartet auf die Installation
  final bool upgradeReady;

  factory SystemStatus.fromJson(Json j) =>
      SystemStatus(crashed: j['is_system_crashed'] == true, upgradeReady: j['upgrade_ready'] == true);
}

/// Unterbrechungsfreie Stromversorgung (SYNO.Core.ExternalDevice.UPS)
class Ups {
  const Ups({required this.enabled, this.connected = false, this.status = '', this.model = '', this.charge = 0});

  /// In DSM eingerichtet
  final bool enabled;
  final bool connected;

  /// Zustand, wie DSM ihn nennt
  final String status;
  final String model;

  /// Ladung in Prozent
  final int charge;

  factory Ups.fromJson(Json j) => Ups(
    enabled: j['enable'] == true,
    connected: j['usb_ups_connect'] == true,
    status: _text(j['status']),
    model: [j['manufacture'], j['model']].map(_text).where((t) => t.isNotEmpty).join(' '),
    charge: _int(j['charge']),
  );
}

/// Wie viele externe Datenträger angeschlossen sind
typedef External = ({int usb, int esata});

/// Datenverkehr eines Netzwerkanschlusses in Bytes je Sekunde
class Port {
  const Port({required this.name, required this.rx, required this.tx});

  /// „eth0“
  final String name;
  final int rx;
  final int tx;

  String get label => _lanLabel(name);
}

/// Synology zählt die Anschlüsse ab 1: „eth0“ ist „LAN 1“. Andere Namen (z. B. „bond0“) haben keine Nummer.
int? _lanNumber(String name) => name.startsWith('eth') ? _int(name.substring(3)) + 1 : null;

String _lanLabel(String name) => switch (_lanNumber(name)) {
  final n? => 'LAN $n',
  null => name,
};

/// Ein Netzwerkanschluss und ob an ihm eine Verbindung besteht (SYNO.Core.Network.Interface)
class Link {
  const Link({required this.name, required this.connected, this.speed = 0});

  /// „eth0“
  final String name;
  final bool connected;

  /// Mbit/s; nicht positiv, wenn die NAS kein Tempo nennt
  final int speed;

  /// Nummer am Gerät; ohne ist es kein eingebauter Anschluss (z. B. „pppoe“)
  int? get number => _lanNumber(name);

  String get label => _lanLabel(name);

  factory Link.fromJson(Json j) =>
      Link(name: _text(j['ifname']), connected: j['status'] == 'connected', speed: _int(j['speed']));
}

/// Was ein Laufwerk gerade tut
class DiskLoad {
  const DiskLoad({required this.read, required this.write, required this.utilization});

  /// Bytes je Sekunde
  final int read;
  final int write;

  /// Prozent
  final int utilization;
}

/// Auslastung im Augenblick (SYNO.Core.System.Utilization)
class Utilization {
  const Utilization({
    required this.cpu,
    required this.memory,
    required this.rx,
    required this.tx,
    this.cpuUser = 0,
    this.cpuSystem = 0,
    this.cpuOther = 0,
    this.load = const [],
    this.memorySize = 0,
    this.memoryFree = 0,
    this.memoryCached = 0,
    this.swap = 0,
    this.ports = const [],
    this.disks = const {},
  });

  /// Prozent
  final int cpu;
  final int cpuUser;
  final int cpuSystem;
  final int cpuOther;

  /// Systemlast über 1, 5 und 15 Minuten
  final List<double> load;

  /// Belegter Arbeitsspeicher und Auslagerung in Prozent
  final int memory;
  final int swap;

  /// Bytes
  final int memorySize;
  final int memoryFree;
  final int memoryCached;

  /// Bytes je Sekunde über alle Anschlüsse
  final int rx;
  final int tx;
  final List<Port> ports;

  /// Kennung des Laufwerks („sda“) → Auslastung
  final Map<String, DiskLoad> disks;

  factory Utilization.fromJson(Json j) {
    final cpu = _map(j['cpu']);
    final memory = _map(j['memory']);
    final network = jsonList(j['network']);
    final total = network.where((n) => n['device'] == 'total').firstOrNull ?? const {};
    final (user, system, other) = (_int(cpu['user_load']), _int(cpu['system_load']), _int(cpu['other_load']));
    return Utilization(
      cpu: (user + system + other).clamp(0, 100),
      cpuUser: user,
      cpuSystem: system,
      cpuOther: other,
      // DSM meldet die Last mal hundert
      load: [
        for (final k in ['1min_load', '5min_load', '15min_load'])
          if (cpu[k] != null) _int(cpu[k]) / 100,
      ],
      memory: _int(memory['real_usage']).clamp(0, 100),
      swap: _int(memory['swap_usage']).clamp(0, 100),
      // Der Speicher kommt in Kilobyte
      memorySize: _int(memory['memory_size']) * 1024,
      memoryFree: _int(memory['avail_real']) * 1024,
      memoryCached: _int(memory['cached']) * 1024,
      rx: _int(total['rx']),
      tx: _int(total['tx']),
      ports: [
        for (final n in network)
          if (n['device'] != 'total') Port(name: _text(n['device']), rx: _int(n['rx']), tx: _int(n['tx'])),
      ],
      disks: {
        for (final d in jsonList(_map(j['disk'])['disk']))
          _text(d['device']): DiskLoad(
            read: _int(d['read_byte']),
            write: _int(d['write_byte']),
            utilization: _int(d['utilization']),
          ),
      },
    );
  }
}

class Volume {
  const Volume({
    required this.id,
    required this.status,
    required this.total,
    required this.used,
    this.fs = '',
    this.raid = '',
    this.path = '',
    this.pool = '',
    this.encrypted = false,
  });

  /// „volume_1“
  final String id;
  final String status;

  /// Bytes
  final int total;
  final int used;

  /// Dateisystem („btrfs“), RAID-Typ („RAID 6“), Pfad („/volume1“)
  final String fs;
  final String raid;
  final String path;

  /// Kennung des Speicherpools, auf dem das Volume liegt
  final String pool;
  final bool encrypted;

  int get free => total - used;
  double get percent => total == 0 ? 0 : used * 100 / total;
  bool get healthy => status == 'normal';
  bool get nearlyFull => percent >= 90;

  /// Die Nummer hinter „volume_“
  String get number => id.replaceFirst(RegExp(r'^\D+'), '');

  factory Volume.fromJson(Json j) {
    final size = _map(j['size']);
    return Volume(
      id: _text(j['id']),
      status: _text(j['status']),
      total: _int(size['total']),
      used: _int(size['used']),
      fs: _text(j['fs_type']),
      raid: _raid(j['device_type']),
      path: _text(j['vol_path']),
      pool: _text(j['pool_path']),
      encrypted: j['is_encrypted'] == true,
    );
  }
}

class Disk {
  const Disk({
    required this.id,
    required this.name,
    required this.slot,
    required this.model,
    required this.status,
    required this.smartStatus,
    required this.temp,
    required this.size,
    this.m2 = false,
    this.vendor = '',
    this.firmware = '',
    this.type = '',
    this.location = '',
    this.serial = '',
    this.usedBy = '',
    this.remainLife,
    this.unc,
    this.smartSupported = false,
    this.device = '',
  });

  final String id;
  final String name;

  /// Nummer des Schachts
  final int slot;
  final String model;
  final String status;
  final String smartStatus;
  final int temp;

  /// Bytes
  final int size;

  /// Steckkarte statt Schacht (z. B. SSD-Cache); ihre Nummern zählen getrennt von den Schächten
  final bool m2;
  final String vendor;
  final String firmware;

  /// „SATA“, „M.2 NVMe“
  final String type;

  /// Wo das Laufwerk steckt („DS2419+, PCIe 1, M.2 slot“)
  final String location;
  final String serial;

  /// Kennung des Speicherpools oder Caches, zu dem das Laufwerk gehört
  final String usedBy;

  /// Restlebensdauer in Prozent, nur bei SSDs
  final int? remainLife;

  /// Nicht korrigierbare Lesefehler, soweit das Laufwerk sie zählt
  final int? unc;

  /// Kann DSM auf diesem Laufwerk einen S.M.A.R.T.-Test starten?
  final bool smartSupported;

  /// Gerätepfad für die S.M.A.R.T.-Abrufe, z. B. „/dev/sda“
  final String device;

  bool get healthy => status == 'normal' && (smartStatus.isEmpty || smartStatus == 'normal');

  factory Disk.fromJson(Json j) => Disk(
    id: _text(j['id']),
    name: _text(j['name']),
    slot: _int(j['num_id']),
    model: _text(j['model']),
    status: _text(j['status']),
    smartStatus: _text(j['smart_status']),
    temp: _int(j['temp']),
    size: _int(j['size_total']),
    m2: _text(j['diskType']).startsWith('M.2'),
    vendor: _text(j['vendor']),
    firmware: _text(j['firm']),
    type: _text(j['diskType']),
    location: _text(_map(j['container'])['str']),
    serial: _text(j['serial']),
    usedBy: _text(j['used_by']),
    remainLife: _known(_map(j['remain_life'])['value']),
    unc: _known(j['unc']),
    smartSupported: j['smart_test_support'] == true,
    device: _text(j['device']).isNotEmpty ? _text(j['device']) : (j['id'] == null ? '' : '/dev/${j['id']}'),
  );
}

/// Ein Speicherpool: der RAID-Verbund unter den Volumes
class Pool {
  const Pool({
    required this.id,
    required this.number,
    required this.status,
    this.raid = '',
    this.total = 0,
    this.disks = 0,
    this.healthyDisks = 0,
    this.scrubStatus = '',
    this.lastScrub,
  });

  /// „reuse_1“
  final String id;
  final int number;
  final String status;
  final String raid;

  /// Bytes
  final int total;

  /// Vorgesehene und davon intakte Laufwerke
  final int disks;
  final int healthyDisks;

  /// Datenbereinigung: Zustand und letzter Lauf
  final String scrubStatus;
  final DateTime? lastScrub;

  bool get healthy => status == 'normal';

  factory Pool.fromJson(Json j) {
    final raids = jsonList(j['raids']);
    return Pool(
      id: _text(j['id']),
      number: _int(j['num_id']),
      status: _text(j['status']),
      raid: _raid(j['device_type']),
      total: _int(_map(j['size'])['total']),
      disks: raids.fold(0, (n, r) => n + _int(r['designedDiskCount'])),
      healthyDisks: raids.fold(0, (n, r) => n + _int(r['normalDevCount'])),
      scrubStatus: _text(j['scrubbingStatus']),
      lastScrub: _time(j['last_done_time']),
    );
  }
}

/// Ein SSD-Cache vor einem Volume
class Cache {
  const Cache({
    required this.id,
    required this.status,
    this.raid = '',
    this.mode = '',
    this.volume = '',
    this.total = 0,
    this.occupied = 0,
    this.hitRate,
    this.hitRateWrite,
  });

  final String id;
  final String status;
  final String raid;

  /// „write“: Lesen und Schreiben, „read“: nur Lesen
  final String mode;

  /// Kennung des Volumes, das der Cache beschleunigt
  final String volume;

  /// Bytes
  final int total;
  final int occupied;

  /// Treffer in Prozent
  final int? hitRate;
  final int? hitRateWrite;

  bool get healthy => status == 'normal';

  factory Cache.fromJson(Json j) {
    final size = _map(j['size']);
    return Cache(
      id: _text(j['id']),
      status: _text(j['status']),
      raid: _raid(j['device_type']),
      mode: _text(j['mode']),
      volume: _text(j['mountSpaceId']),
      total: _int(size['total']),
      occupied: _int(size['occupied']),
      hitRate: _known(j['hit_rate']),
      hitRateWrite: _known(j['hit_rate_write']),
    );
  }
}

/// Volumes, Pools, Caches und Laufwerke (SYNO.Storage.CGI.Storage)
class Storage {
  Storage({
    required this.volumes,
    required List<Disk> disks,
    this._bays = 0,
    this.pools = const [],
    this.caches = const [],
  }) : bayDisks = _sorted(disks.where((d) => !d.m2)),
       m2Disks = _sorted(disks.where((d) => d.m2));

  final List<Volume> volumes;
  final List<Pool> pools;
  final List<Cache> caches;

  /// Laufwerke in den Schächten und auf Steckkarten, jeweils nach Nummer
  final List<Disk> bayDisks;
  final List<Disk> m2Disks;
  final int _bays;

  /// Schächte des Geräts, auch leere. Nennt die NAS keine Zahl, zählt der höchste belegte.
  int get bays => bayDisks.fold(_bays, (n, d) => math.max(n, d.slot));
  List<Disk> get disks => [...bayDisks, ...m2Disks];

  bool get healthy =>
      volumes.every((v) => v.healthy) &&
      pools.every((p) => p.healthy) &&
      caches.every((c) => c.healthy) &&
      disks.every((d) => d.healthy);

  static List<Disk> _sorted(Iterable<Disk> disks) => disks.toList()..sort((a, b) => a.slot.compareTo(b.slot));

  factory Storage.fromJson(Json j) => Storage(
    volumes: [for (final v in jsonList(j['volumes'])) Volume.fromJson(v)],
    pools: [for (final p in jsonList(j['storagePools'])) Pool.fromJson(p)],
    caches: [for (final c in jsonList(j['ssdCaches'])) Cache.fromJson(c)],
    disks: [for (final d in jsonList(j['disks'])) Disk.fromJson(d)],
    bays: _int(_map(j['env'])['bay_number']),
  );
}

/// Ein Projekt im Container Manager (docker compose)
class Project {
  const Project({required this.name, required this.running, this.containers = 0, this.path = ''});

  final String name;
  final bool running;
  final int containers;

  /// Ordner auf der NAS, z. B. „/docker/immich“
  final String path;

  factory Project.fromJson(Json j) => Project(
    name: _text(j['name']),
    running: j['status'] == 'RUNNING',
    containers: switch (j['containerIds']) {
      final List ids => ids.length,
      _ => 0,
    },
    path: _text(j['share_path']),
  );
}

/// Ein Container im Container Manager
class NasContainer {
  const NasContainer({
    required this.name,
    required this.running,
    this.image = '',
    this.upStatus = '',
    this.health = '',
    this.command = '',
    this.project = '',
    this.address = '',
    this.started,
  });

  final String name;
  final bool running;
  final String image;

  /// Laufzeit in den Worten von Docker („Up 3 weeks (healthy)“)
  final String upStatus;

  /// Ergebnis der Selbstprüfung („healthy“), wenn der Container eine hat
  final String health;
  final String command;

  /// Compose-Projekt, zu dem der Container gehört
  final String project;

  /// Adresse im Netz der Container
  final String address;
  final DateTime? started;

  factory NasContainer.fromJson(Json j) {
    final state = _map(j['State']);
    final networks = _map(_map(j['NetworkSettings'])['Networks']).values;
    return NasContainer(
      name: _text(j['name']),
      running: _text(j['status'] ?? j['state']) == 'running',
      image: _text(j['image']),
      upStatus: _text(j['up_status']),
      health: _text(_map(state['Health'])['Status']),
      command: _text(j['cmd']),
      project: _text(_map(j['Labels'])['com.docker.compose.project']),
      address: networks.map((n) => _text(_map(n)['IPAddress'])).where((a) => a.isNotEmpty).join(', '),
      // Docker meldet ein Jahr 1 für „nie“
      started: switch (DateTime.tryParse(_text(state['StartedAt']))) {
        final t? when t.year > 1970 => t.toLocal(),
        _ => null,
      },
    );
  }
}

/// Eine geplante Aufgabe
class Task {
  const Task({required this.name, required this.enabled, this.action = '', this.next = '', this.owner = ''});

  final String name;
  final bool enabled;
  final String action;

  /// Nächster Lauf, wie DSM ihn nennt („2026-12-25 06:00“ oder „bootup“)
  final String next;
  final String owner;

  factory Task.fromJson(Json j) => Task(
    name: _text(j['name']),
    enabled: j['enable'] == true,
    action: _text(j['action'] ?? j['type']),
    next: _text(j['next_trigger_time']),
    owner: _text(j['owner']),
  );
}

class User {
  const User({required this.name, required this.active, this.description = ''});

  final String name;
  final bool active;
  final String description;

  /// `expired` ist „normal“, „now“ (deaktiviert) oder ein Ablaufdatum
  factory User.fromJson(Json j) => User(
    name: _text(j['name']),
    active: j['expired'] != true && j['expired'] != 'now',
    description: _text(j['description']),
  );
}

enum LogLevel { info, warning, error }

class LogEntry {
  const LogEntry({required this.time, required this.text, required this.level, this.who = '', this.type = ''});

  final String time;
  final String text;
  final LogLevel level;

  /// Wer es ausgelöst hat („SYSTEM“ oder ein Konto) und aus welchem Protokoll es stammt
  final String who;
  final String type;

  factory LogEntry.fromJson(Json j) {
    final level = _text(j['level']).toLowerCase();
    return LogEntry(
      time: switch (j['time']) {
        // Sekunden seit 1970, als Ortszeit „2026-12-24 17:49:07“
        final num seconds => '${DateTime.fromMillisecondsSinceEpoch(seconds.toInt() * 1000)}'.split('.').first,
        final other => _text(other),
      },
      text: _text(j['descr'] ?? j['event'] ?? j['msg']),
      who: _text(j['who'] ?? j['user']),
      type: _text(j['logtype']),
      level: level.startsWith('warn')
          ? LogLevel.warning
          : (level.startsWith('err') || level.startsWith('crit') ? LogLevel.error : LogLevel.info),
    );
  }
}

/// Die neuesten Einträge und wie viele das Protokoll insgesamt hat
class Logs {
  const Logs({required this.entries, required this.total});

  final List<LogEntry> entries;
  final int total;

  factory Logs.fromJson(Json j) {
    final entries = [for (final l in jsonList(j['items'] ?? j['logs'])) LogEntry.fromJson(l)];
    return Logs(entries: entries, total: math.max(_int(j['total']), entries.length));
  }

  /// Für die Startseite: gibt es Warnungen oder Fehler, die neuesten davon, sonst die neuesten Einträge
  List<LogEntry> highlights(int count) {
    final problems = entries.where((e) => e.level != LogLevel.info);
    return (problems.isEmpty ? entries : problems).take(count).toList();
  }
}

/// Ergebnis des Sicherheitsberaters: „safe“, „outOfDate“, „warning“, „risk“ oder „danger“
class SecurityScan {
  const SecurityScan({required this.status, this.lastScan});

  final String status;
  final DateTime? lastScan;

  bool get safe => status == 'safe';

  factory SecurityScan.fromJson(Json j) =>
      SecurityScan(status: _text(j['sysStatus']), lastScan: _time(j['lastScanTime']));
}

class Certificate {
  const Certificate({required this.name, required this.validTill, this.isDefault = false, this.broken = false});

  final String name;
  final DateTime? validTill;
  final bool isDefault;
  final bool broken;

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  /// „Mar 18 18:36:50 2027 GMT“, wie OpenSSL es schreibt
  static DateTime? _openSsl(String text) {
    final parts = text.split(RegExp(r'\s+'));
    if (parts.length < 4) return null;
    final month = _months.indexOf(parts[0]) + 1;
    final day = int.tryParse(parts[1]);
    final year = int.tryParse(parts[3]);
    final clock = parts[2].split(':').map(int.tryParse).toList();
    if (month == 0 || day == null || year == null || clock.length != 3 || clock.contains(null)) return null;
    return DateTime.utc(year, month, day, clock[0]!, clock[1]!, clock[2]!);
  }

  factory Certificate.fromJson(Json j) => Certificate(
    name: _text(j['desc']),
    validTill: _openSsl(_text(j['valid_till'])),
    isDefault: j['is_default'] == true,
    broken: j['is_broken'] == true,
  );
}

class DdnsRecord {
  const DdnsRecord({required this.provider, required this.ok, this.lastUpdated = ''});

  final String provider;

  /// DSM meldet „service_ddns_normal“, wenn die letzte Aktualisierung geklappt hat
  final bool ok;
  final String lastUpdated;

  factory DdnsRecord.fromJson(Json j) => DdnsRecord(
    provider: _text(j['provider']),
    ok: _text(j['status']) == 'service_ddns_normal',
    lastUpdated: _text(j['lastupdated']),
  );
}

/// Eine Anmeldung, die gerade besteht: wer, worüber und seit wann
class Connection {
  const Connection({required this.who, required this.kind, required this.since});

  final String who;
  final String kind;
  final String since;

  factory Connection.fromJson(Json j) => Connection(
    who: _text(j['who']),
    kind: _text(j['descr']).isEmpty ? _text(j['type']) : _text(j['descr']),
    since: _text(j['time']),
  );
}

/// Was die Startseite aus einer einfachen Antwort braucht: eine Zahl oder ein Ja/Nein
int countIn(Json j, String list) => math.max(_int(j['total']), jsonList(j[list]).length);
bool updateAvailableIn(Json j) => _map(j['update'])['available'] == true;

/// Stand des S.M.A.R.T.-Tests eines Laufwerks
class SmartTest {
  const SmartTest({required this.running, this.remain, this.lastResult = '', this.lastTime = ''});

  final bool running;

  /// Was noch zu prüfen ist, in Prozent; nur während eines Tests
  final int? remain;

  /// „completed“ oder eine Fehlermeldung von DSM
  final String lastResult;
  final String lastTime;

  bool get lastPassed => lastResult == 'completed';

  factory SmartTest.fromJson(Json j) {
    final info = jsonList(j['testInfo']).firstOrNull ?? const <String, dynamic>{};
    return SmartTest(
      running: info['testing'] == true,
      remain: int.tryParse(_text(info['remain']).replaceAll('%', '').trim()),
      lastResult: _text(info['latest_test_result']),
      lastTime: _text(j['latest_test_time']),
    );
  }
}

/// Ein S.M.A.R.T.-Wert, wie ihn das Laufwerk meldet
class SmartAttribute {
  const SmartAttribute({required this.id, required this.name, required this.raw, this.ok = true});

  final String id;
  final String name;
  final String raw;
  final bool ok;

  factory SmartAttribute.fromJson(Json j) =>
      SmartAttribute(id: _text(j['id']), name: _text(j['name']), raw: _text(j['raw']), ok: _text(j['status']) == 'OK');
}

/// Zustand eines Laufwerks laut S.M.A.R.T.: Betriebsstunden, Gesamturteil und die einzelnen Werte
class SmartHealth {
  const SmartHealth({this.powerOnHours, this.status = '', this.attributes = const []});

  final int? powerOnHours;
  final String status;
  final List<SmartAttribute> attributes;

  factory SmartHealth.fromJson(Json j) {
    final info = _map(j['healthInfo']);
    final overview = _map(info['overview']);
    return SmartHealth(
      powerOnHours: int.tryParse(_text(overview['poweron'])),
      status: _text(overview['smart']),
      attributes: jsonList(info['smartInfo']).map(SmartAttribute.fromJson).toList(),
    );
  }
}

/// Ein installiertes Paket aus dem Paket-Zentrum
class Package {
  const Package({required this.id, required this.name, required this.version, this.running = false});

  final String id;
  final String name;
  final String version;
  final bool running;

  factory Package.fromJson(Json j) => Package(
    id: _text(j['id']),
    name: _text(j['name']),
    version: _text(j['version']),
    running: _text(_map(j['additional'])['status']) == 'running',
  );

  /// Synology-Versionen wie „3.2.3-25557“: entscheidend ist die Build-Nummer hinter dem letzten Strich
  static int build(String version) => int.tryParse(version.split('-').last) ?? 0;
}

/// Wie viele installierte Pakete der Paket-Server in einer neueren Version anbietet
int updatesFor(List<Package> installed, Map<String, String> offered) => installed
    .where(
      (p) => switch (offered[p.id]) {
        final v? => Package.build(v) > Package.build(p.version),
        null => false,
      },
    )
    .length;
