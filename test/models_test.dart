import 'package:servatorium/core/format.dart';
import 'package:servatorium/core/models.dart';
import 'package:servatorium/data/nas.dart';
import 'package:flutter_test/flutter_test.dart';

// Die Antworten haben die Form, die ein DS2419+ mit DSM 7.4.1 liefert; die Werte sind erfunden.
void main() {
  test('Speicher: Laufwerke nach Schacht, Zustand und Belegung', () {
    final s = Storage.fromJson({
      'volumes': [
        {
          'id': 'volume_1',
          'status': 'normal',
          'fs_type': 'btrfs',
          'device_type': 'raid_6',
          'vol_path': '/volume1',
          'pool_path': 'reuse_1',
          'is_encrypted': false,
          'size': {'total': '1000', 'used': '947'},
        },
        {
          'id': 'volume_2',
          'status': 'degraded',
          'size': {'total': 0, 'used': 0},
        },
      ],
      'disks': [
        {
          'id': 'sdb',
          'num_id': 2,
          'status': 'normal',
          'smart_status': 'normal',
          'temp': 36,
          'size_total': '4000787030016',
        },
        {'id': 'sda', 'num_id': 1, 'status': 'normal', 'smart_status': 'abnormal', 'temp': '34'},
        {'id': 'sdc', 'num_id': 3, 'status': 'normal'},
        'kein Eintrag',
      ],
    });
    expect(s.disks.map((d) => d.id), ['sda', 'sdb', 'sdc']);
    expect(s.disks.map((d) => d.healthy), [false, true, true]);
    expect(s.disks.first.temp, 34);
    expect(s.disks[1].size, 4000787030016);
    final [full, broken] = s.volumes;
    expect((full.number, full.free, full.percent, full.nearlyFull, full.healthy), ('1', 53, 94.7, true, true));
    expect(
      (full.fs, full.raid, full.path, full.pool, full.encrypted),
      ('btrfs', 'RAID 6', '/volume1', 'reuse_1', false),
    );
    expect((broken.percent, broken.healthy), (0, false));
    expect(s.healthy, isFalse);
    expect(Storage.fromJson(const {}).disks, isEmpty);
  });

  test('Steckkarten zählen nicht als Schächte; alle Angaben eines Laufwerks', () {
    final s = Storage.fromJson({
      'env': {'bay_number': '12'},
      'disks': [
        {
          'id': 'nvme0n1',
          'name': 'Cache-Gerät 1-2',
          'num_id': 2,
          'diskType': 'M.2 NVMe',
          'status': 'normal',
          'temp': 40,
          'vendor': 'Crucial',
          'firm': 'VACR001',
          'serial': 'X1',
          'used_by': 'shared_cache_1',
          'container': {'str': 'DS2419+, PCIe 1, M.2 slot', 'type': 'internal'},
          'remain_life': {'trustable': true, 'value': 92},
          'unc': -1,
          'smart_test_support': false,
        },
        {
          'id': 'sdb',
          'name': 'Laufwerk 2',
          'num_id': 2,
          'diskType': 'SATA',
          'status': 'normal',
          'temp': 35,
          'remain_life': {'trustable': true, 'value': -1},
          'unc': 0,
          'smart_test_support': true,
        },
        {'id': 'nvme1n1', 'name': 'Cache-Gerät 1-1', 'num_id': 1, 'diskType': 'M.2 NVMe', 'status': 'crashed'},
        {'id': 'sda', 'name': 'Laufwerk 1', 'num_id': 1, 'diskType': 'SATA', 'status': 'normal', 'temp': 35},
      ],
    });
    expect(s.bays, 12);
    expect(s.bayDisks.map((d) => d.id), ['sda', 'sdb']);
    expect(s.m2Disks.map((d) => d.name), ['Cache-Gerät 1-1', 'Cache-Gerät 1-2']);
    // Auch eine Steckkarte mit Problem macht den Speicher auffällig
    expect(s.healthy, isFalse);

    final ssd = s.m2Disks.last;
    expect(
      (ssd.vendor, ssd.firmware, ssd.type, ssd.serial, ssd.usedBy),
      ('Crucial', 'VACR001', 'M.2 NVMe', 'X1', 'shared_cache_1'),
    );
    expect((ssd.location, ssd.remainLife, ssd.unc, ssd.smartSupported), ('DS2419+, PCIe 1, M.2 slot', 92, null, false));
    final hdd = s.bayDisks.last;
    expect((hdd.remainLife, hdd.unc, hdd.smartSupported), (null, 0, true));

    // Ohne Angabe der NAS zählt der höchste belegte Schacht
    expect(
      Storage.fromJson({
        'disks': [
          {'id': 'sdc', 'num_id': 3},
        ],
      }).bays,
      3,
    );
  });

  test('Speicherpool und SSD-Cache', () {
    final s = Storage.fromJson({
      'storagePools': [
        {
          'id': 'reuse_1',
          'num_id': 1,
          'status': 'normal',
          'device_type': 'raid_6',
          'size': {'total': '119952995123200', 'used': '119952995123200'},
          'last_done_time': 1794067653,
          'raids': [
            {'designedDiskCount': 12, 'normalDevCount': 11},
          ],
        },
      ],
      'ssdCaches': [
        {
          'id': 'alloc_cache_1_1',
          'status': 'normal',
          'device_type': 'raid_1',
          'mode': 'write',
          'mountSpaceId': 'volume_1',
          'hit_rate': 94,
          'hit_rate_write': 99,
          'size': {'occupied': '2894659584', 'total': '999653638144'},
        },
        {'id': 'alt', 'status': 'crashed', 'last_done_time': 0},
      ],
    });
    final pool = s.pools.single;
    expect((pool.number, pool.raid, pool.total, pool.disks, pool.healthyDisks), (1, 'RAID 6', 119952995123200, 12, 11));
    expect(pool.lastScrub, DateTime.fromMillisecondsSinceEpoch(1794067653000));
    final cache = s.caches.first;
    expect(
      (cache.raid, cache.mode, cache.volume, cache.hitRate, cache.hitRateWrite),
      ('RAID 1', 'write', 'volume_1', 94, 99),
    );
    expect((cache.total, cache.occupied), (999653638144, 2894659584));
    expect(s.caches.last.hitRate, isNull);
    // Ein ausgefallener Cache macht den Speicher auffällig
    expect(s.healthy, isFalse);
  });

  test('Gerät und Auslastung: Prozessor, Arbeitsspeicher, Anschlüsse, Laufwerke', () {
    final d = DeviceInfo.fromJson({
      'model': 'DS2419+',
      'ram': 32768,
      'serial': 'ABC',
      'temperature': 55,
      'temperature_warn': true,
      'time': 'Thu Dec 24 18:53:59 2026',
      'uptime': 2921034,
      'version_string': 'DSM 7.4.1-90080 Update 2',
    });
    expect(
      (d.model, d.ram, d.serial, d.temperature, d.temperatureWarn, d.time),
      ('DS2419+', 32768, 'ABC', 55, true, 'Thu Dec 24 18:53:59 2026'),
    );

    final u = Utilization.fromJson({
      'cpu': {'15min_load': 67, '1min_load': 155, '5min_load': 83, 'user_load': 12, 'system_load': 5, 'other_load': 1},
      'memory': {'real_usage': 41, 'swap_usage': 61, 'memory_size': 33554432, 'avail_real': 774148, 'cached': 26483280},
      'network': [
        {'device': 'total', 'rx': 300, 'tx': 400},
        {'device': 'eth0', 'rx': 300, 'tx': 400},
        {'device': 'eth1', 'rx': 0, 'tx': 0},
        {'device': 'bond0', 'rx': 0, 'tx': 0},
      ],
      'disk': {
        'disk': [
          {'device': 'sda', 'read_byte': 1677721, 'write_byte': 3516825, 'utilization': 21},
        ],
        'total': {'device': 'total', 'utilization': 20},
      },
    });
    expect((u.cpu, u.cpuUser, u.cpuSystem, u.cpuOther), (18, 12, 5, 1));
    expect(u.load, [1.55, 0.83, 0.67]);
    expect(
      (u.memory, u.swap, u.memorySize, u.memoryFree, u.memoryCached),
      (41, 61, 34359738368, 792727552, 27118878720),
    );
    expect((u.rx, u.tx), (300, 400));
    expect(u.ports.map((p) => p.label), ['LAN 1', 'LAN 2', 'bond0']);
    final load = u.disks['sda']!;
    expect((load.read, load.write, load.utilization), (1677721, 3516825, 21));

    final empty = Utilization.fromJson(const {});
    expect((empty.cpu, empty.memory, empty.rx, empty.tx), (0, 0, 0, 0));
    expect([...empty.load, ...empty.ports, ...empty.disks.keys], isEmpty);
  });

  test('Ausstattung, Systemzustand und USV', () {
    final s = SystemInfo.fromJson({
      'cpu_clock_speed': 2099,
      'cpu_cores': '4',
      'cpu_family': 'Atom',
      'cpu_series': 'C3538',
      'cpu_vendor': 'INTEL',
      'enabled_ntp': true,
      'external_pci_slot_info': [
        {'Occupied': 'yes', 'Recognized': 'yes', 'cardName': 'M2D20', 'slot': '1'},
        {'Occupied': 'no', 'cardName': '', 'slot': '2'},
      ],
      'firmware_date': '2026/11/20',
      'ntp_server': 'time.example.org',
      'time': '2026-12-24 20:04:19',
      'time_zone': 'Amsterdam',
      'time_zone_desc': '(GMT+01:00) Amsterdam, Berlin, Rome, Stockholm, Vienna',
      'usb_dev': [
        {'cls': 'hub', 'producer': 'Genesys Logic, Inc.', 'product': '4-port hub'},
      ],
    });
    expect(
      (s.cpu, s.cores, s.clock, s.firmwareDate, s.time),
      ('INTEL Atom C3538', 4, 2099, '2026/11/20', '2026-12-24 20:04:19'),
    );
    expect((s.timeZone, s.ntpServer), ('(GMT+01:00) Amsterdam, Berlin, Rome, Stockholm, Vienna', 'time.example.org'));
    expect(s.cards, [(slot: '1', name: 'M2D20')]);
    expect(s.usb, ['Genesys Logic, Inc. 4-port hub']);
    // Ohne Abgleich der Uhr gibt es keinen Zeitserver zu nennen
    expect(SystemInfo.fromJson({'enabled_ntp': false, 'ntp_server': 'time.example.org'}).ntpServer, '');

    final status = SystemStatus.fromJson({'is_system_crashed': false, 'upgrade_ready': true});
    expect((status.crashed, status.upgradeReady), (false, true));

    final off = Ups.fromJson({
      'enable': false,
      'usb_ups_connect': false,
      'status': 'usb_ups_status_unknown',
      'charge': 0,
    });
    expect((off.enabled, off.connected, off.status, off.model), (false, false, 'usb_ups_status_unknown', ''));
    final on = Ups.fromJson({
      'enable': true,
      'usb_ups_connect': true,
      'manufacture': 'APC',
      'model': 'Back-UPS',
      'charge': 97,
    });
    expect((on.enabled, on.connected, on.model, on.charge), (true, true, 'APC Back-UPS', 97));
  });

  test('Container, Aufgaben, Benutzer und Protokoll', () {
    final c = NasContainer.fromJson({
      'name': 'fotos_server',
      'status': 'running',
      'image': 'example.org/fotos/server:release',
      'up_status': 'Up 3 weeks (healthy)',
      'cmd': 'tini -- start.sh',
      'Labels': {'com.docker.compose.project': 'fotos'},
      'NetworkSettings': {
        'Networks': {
          'fotos_default': {'IPAddress': '192.168.48.5'},
        },
      },
      'State': {
        'StartedAt': '2026-11-28T20:08:20.367549989Z',
        'Health': {'Status': 'healthy'},
      },
    });
    expect(
      (c.running, c.image, c.upStatus, c.health),
      (true, 'example.org/fotos/server:release', 'Up 3 weeks (healthy)', 'healthy'),
    );
    expect((c.command, c.project, c.address), ('tini -- start.sh', 'fotos', '192.168.48.5'));
    expect(c.started!.toUtc(), DateTime.utc(2026, 11, 28, 20, 8, 20, 367, 549));
    final stopped = NasContainer.fromJson({
      'name': 'a',
      'status': 'stopped',
      'State': {'StartedAt': '0001-01-01T00:00:00Z'},
    });
    expect((stopped.running, stopped.started, stopped.health), (false, null, ''));

    final task = Task.fromJson({
      'name': 'Aufräumen',
      'action': 'Ausführen: find',
      'enable': false,
      'next_trigger_time': '2026-12-25 06:00',
      'owner': 'peter',
      'type': 'script',
    });
    expect(
      (task.name, task.action, task.enabled, task.next, task.owner),
      ('Aufräumen', 'Ausführen: find', false, '2026-12-25 06:00', 'peter'),
    );
    expect(User.fromJson({'name': 'peter', 'expired': 'normal', 'description': 'Verwalter'}).active, isTrue);
    expect(User.fromJson({'name': 'gast', 'expired': 'now'}).active, isFalse);

    final logs = Logs.fromJson({
      'items': [
        {
          'descr': 'Platz wird knapp',
          'level': 'warn',
          'logtype': 'System',
          'time': '2026/12/24 10:00:00',
          'who': 'SYSTEM',
        },
        {'level': 'err', 'descr': 'x'},
      ],
      'total': 1387,
    });
    expect(logs.total, 1387);
    final log = logs.entries.first;
    expect(
      (log.level, log.text, log.who, log.type, log.time),
      (LogLevel.warning, 'Platz wird knapp', 'SYSTEM', 'System', '2026/12/24 10:00:00'),
    );
    expect(logs.entries.last.level, LogLevel.error);
    // Zeit als Sekunden seit 1970 wird lesbar, in der Zeitzone des Geräts
    expect(
      LogEntry.fromJson({'time': 1798130957, 'event': 'x'}).time,
      matches(RegExp(r'^2026-12-2\d \d\d:\d\d:\d\d$')),
    );
    // Ältere Fassungen nennen die Liste „logs“ und keine Gesamtzahl
    expect(
      Logs.fromJson({
        'logs': [
          {'event': 'x'},
        ],
      }).total,
      1,
    );
  });

  test('Diagnose: Kennungen und Netzadressen werden unkenntlich', () {
    expect(
      masked({
        'model': 'DS2419+',
        'serial': '1234ABC',
        'disks': [
          {'id': 'sda', 'serial': 'Z1', 'temp': 34, 'wwn': '5000'},
        ],
        'network': {'mac': '00:11:32:aa:bb:cc', 'rx': 5},
        'hostname': 'meine-nas',
        'text': 'Angemeldet von 93.184.216.34 und 2001:db8:3f2d:a400:211:32ff:fed2:d6fe um 18:53:59, DSM 7.4.1',
        'myds_account': 'jemand@example.org',
        'note': 'Konto jemand@example.org',
        'subject': {
          'common_name': 'nas.example.org',
          'sub_alt_name': ['*.nas.example.org', 'nas.example.org'],
        },
        'did': 'abc,def',
        // „mac“ steckt im Namen, eine Hardware-Adresse ist es nicht
        'machineStatus': 'normal',
        // Derselbe Name an einer Stelle, deren Schlüssel nichts verrät
        'services': [
          {'display_name': 'nas.example.org'},
        ],
        'users': [
          {'name': 'peter'},
        ],
      }),
      {
        'model': 'DS2419+',
        'serial': '***',
        'disks': [
          {'id': 'sda', 'serial': '***', 'temp': 34, 'wwn': '***'},
        ],
        'network': {'mac': '***', 'rx': 5},
        'hostname': '***',
        'text': 'Angemeldet von *** und *** um 18:53:59, DSM 7.4.1',
        'myds_account': '***',
        'note': 'Konto ***',
        'subject': {'common_name': '***', 'sub_alt_name': '***'},
        'did': '***',
        'machineStatus': 'normal',
        'services': [
          {'display_name': '***'},
        ],
        'users': [
          {'name': 'peter'},
        ],
      },
    );
  });

  test('Größen, Anteile und Zeiten in deutscher Schreibweise', () {
    expect(formatBytes(0, 'de'), '0 B');
    expect(formatBytes(1023, 'de'), '1.023 B');
    expect(formatBytes(1536, 'de'), '1,50 KB');
    expect(formatBytes(6146627674112, 'de'), '5,59 TB');
    expect(formatBytes(34359738368, 'de', digits: 0), '32 GB');
    expect(formatRate(19503514, 'de'), '18,6 MB/s');
    expect(formatPercent(94.7, 'de'), '94,7 %');
    expect(formatNumber(1.55, 'de'), '1,55');
    expect(formatTime(DateTime(2026, 12, 4, 6, 5)), '04.12.2026 06:05');
  });

  test('Projekt im Container Manager', () {
    final p = Project.fromJson({
      'name': 'fotos',
      'status': 'RUNNING',
      'containerIds': ['a', 'b'],
      'share_path': '/docker/fotos',
    });
    expect((p.name, p.running, p.containers, p.path), ('fotos', true, 2, '/docker/fotos'));
    expect(Project.fromJson({'name': 'x', 'status': 'STOPPED', 'containerIds': []}).running, isFalse);
  });

  test('Sicherheit, Zertifikat, DDNS und Anmeldungen', () {
    expect(SecurityScan.fromJson({'sysStatus': 'safe', 'lastScanTime': 1797714123}).safe, isTrue);
    expect(SecurityScan.fromJson({'sysStatus': 'risk'}).safe, isFalse);
    final cert = Certificate.fromJson({
      'desc': 'Synology DDNS Certificate',
      'is_default': true,
      'is_broken': false,
      'valid_till': 'Mar 18 18:36:50 2027 GMT',
    });
    expect(cert.validTill, DateTime.utc(2027, 3, 18, 18, 36, 50));
    expect(cert.isDefault, isTrue);
    expect(Certificate.fromJson({'valid_till': 'kaputt'}).validTill, isNull);
    expect(DdnsRecord.fromJson({'status': 'service_ddns_normal', 'provider': 'Synology'}).ok, isTrue);
    expect(DdnsRecord.fromJson({'status': 'service_ddns_error_unknown'}).ok, isFalse);
    final c = Connection.fromJson({'who': 'Peter', 'descr': '', 'type': 'SMB', 'time': '2026/12/24 17:49:05'});
    expect((c.who, c.kind, c.since), ('Peter', 'SMB', '2026/12/24 17:49:05'));
    expect(countIn({'total': 13, 'shares': []}, 'shares'), 13);
    expect(
      countIn({
        'packages': [{}, {}],
      }, 'packages'),
      2,
    );
    expect(
      updateAvailableIn({
        'update': {'available': true},
      }),
      isTrue,
    );
    expect(
      updateAvailableIn({
        'update': {'available': false},
      }),
      isFalse,
    );
  });

  test('Meldungen: Warnungen und Fehler zuerst, ohne sie die neuesten Einträge', () {
    const info = LogEntry(time: '1', text: 'info', level: LogLevel.info);
    const warn = LogEntry(time: '2', text: 'warn', level: LogLevel.warning);
    expect(const Logs(entries: [info, warn, info], total: 3).highlights(5), [warn]);
    expect(const Logs(entries: [info, info, info], total: 3).highlights(2), [info, info]);
  });

  test('S.M.A.R.T.: Teststand und Werte, wie DSM sie liefert', () {
    final running = SmartTest.fromJson({
      'latest_test_time': '2025/09/30 17:24:11',
      'testInfo': [
        {'device': '/dev/sdc', 'latest_test_result': 'completed', 'remain': '90%', 'testing': true},
      ],
    });
    expect((running.running, running.remain, running.lastPassed), (true, 90, true));
    final done = SmartTest.fromJson({
      'latest_test_time': '2026/12/25 21:40:01',
      'testInfo': [
        {'latest_test_result': 'completed', 'remain': '', 'testing': false},
      ],
    });
    expect((done.running, done.remain, done.lastTime), (false, null, '2026/12/25 21:40:01'));
    final health = SmartHealth.fromJson({
      'healthInfo': {
        'overview': {'poweron': '13197', 'smart': 'normal'},
        'smartInfo': [
          {'id': '5', 'name': 'Reallocated_Sector_Ct', 'raw': '0', 'status': 'OK'},
          {'id': '197', 'name': 'Current_Pending_Sector', 'raw': '8', 'status': 'FAILING_NOW'},
        ],
      },
    });
    expect((health.powerOnHours, health.status), (13197, 'normal'));
    expect(health.attributes.map((a) => (a.id, a.ok)), [('5', true), ('197', false)]);
    expect(Disk.fromJson({'id': 'sdc'}).device, '/dev/sdc');
    expect(Disk.fromJson({'id': 'sdc', 'device': '/dev/sata3'}).device, '/dev/sata3');
  });

  test('Pakete: Zustand und Updates über die Build-Nummer', () {
    final p = Package.fromJson({
      'id': 'AntiVirus',
      'name': 'Antivirus Essential',
      'version': '1.6.1-4007',
      'additional': {'status': 'running'},
    });
    expect((p.running, Package.build(p.version)), (true, 4007));
    expect(
      Package.fromJson({
        'additional': {'status': 'stop'},
      }).running,
      isFalse,
    );
    const installed = [
      Package(id: 'a', name: 'A', version: '1.0-10'),
      Package(id: 'b', name: 'B', version: '2.0-20'),
      Package(id: 'c', name: 'C', version: '3.0-30'),
    ];
    // Neuer, gleich und älter (etwa eine installierte Beta): nur das erste zählt
    expect(updatesFor(installed, {'a': '1.1-11', 'b': '2.0-20', 'c': '2.9-29'}), 1);
  });
}
