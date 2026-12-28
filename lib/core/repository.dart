import 'api.dart';
import 'models.dart';

/// Die Aufrufe an DSM, die die App braucht. Außer der Anmeldung ist keiner davon von Synology
/// dokumentiert; Namen und Felder stammen aus den DSM-eigenen Definitionen und müssen an
/// einer echten NAS geprüft sein, bevor sich jemand darauf verlässt.
class Repository {
  Repository(this.api);

  final Api api;

  static const _system = 'SYNO.Core.System';
  static const docker = 'SYNO.Docker.Container';

  Future<DeviceInfo> device() async => DeviceInfo.fromJson(await api.call('SYNO.DSM.Info', 'getinfo'));

  Future<Utilization> utilization() async =>
      Utilization.fromJson(await api.call('SYNO.Core.System.Utilization', 'get'));

  Future<Storage> storage() async => Storage.fromJson(await api.call('SYNO.Storage.CGI.Storage', 'load_info'));

  Future<List<NasContainer>> containers() async {
    final data = await api.call(docker, 'list', params: {'limit': -1, 'offset': 0, 'type': 'all'});
    return [for (final c in jsonList(data['containers'])) NasContainer.fromJson(c)];
  }

  /// Projekte des Container Managers. DSM liefert sie als Zuordnung Kennung → Projekt.
  Future<List<Project>> projects() async {
    final data = await api.call('SYNO.Docker.Project', 'list');
    return [
      for (final p in data.values)
        if (p is Map) Project.fromJson(Json.from(p)),
    ]..sort((a, b) => a.running == b.running ? a.name.compareTo(b.name) : (a.running ? -1 : 1));
  }

  /// Startet oder stoppt über DSM. Am Container Manager vorbei gestoppt, meldete DSM „unerwartet gestoppt“.
  Future<void> setContainer(String name, {required bool run}) =>
      api.call(docker, run ? 'start' : 'stop', params: {'name': name});

  Future<List<Task>> tasks() async {
    final data = await api.call(
      'SYNO.Core.TaskScheduler',
      'list',
      params: {'sort_by': 'name', 'sort_direction': 'ASC', 'offset': 0, 'limit': 200},
    );
    return [for (final t in jsonList(data['tasks'])) Task.fromJson(t)];
  }

  Future<List<User>> users() async {
    final data = await api.call(
      'SYNO.Core.User',
      'list',
      params: {
        'offset': 0,
        'limit': -1,
        'additional': ['description', 'expired'],
      },
    );
    return [for (final u in jsonList(data['users'])) User.fromJson(u)];
  }

  /// Die neuesten Einträge des Protokolls
  Future<Logs> logs() async => Logs.fromJson(await api.call(logApi, 'list', params: {'limit': logLimit}));

  static const logApi = 'SYNO.Core.SyslogClient.Log';

  static const logLimit = 100;

  Future<SystemInfo> system() async => SystemInfo.fromJson(await api.call(_system, 'info'));

  Future<SystemStatus> status() async => SystemStatus.fromJson(await api.call('SYNO.Core.System.Status', 'get'));

  /// Lüftermodus, wie DSM ihn nennt („coolfan“)
  Future<String> fanMode() async => '${(await api.call('SYNO.Core.Hardware.FanSpeed', 'get'))['dual_fan_speed'] ?? ''}';

  Future<Ups> ups() async => Ups.fromJson(await api.call('SYNO.Core.ExternalDevice.UPS', 'get'));

  /// Anschlüsse mit Verbindung und Tempo
  Future<List<Link>> links() async =>
      jsonList((await api.call('SYNO.Core.Network.Interface', 'list'))['list']).map(Link.fromJson).toList();

  Future<External> external() async {
    final [usb, esata] = await Future.wait([
      for (final kind in ['USB', 'eSATA']) api.call('SYNO.Core.ExternalDevice.Storage.$kind', 'list'),
    ]);
    return (usb: jsonList(usb['devices']).length, esata: jsonList(esata['devices']).length);
  }

  // Was die Startseite über Sicherheit und Erreichbarkeit zeigt
  Future<bool> updateAvailable() async => updateAvailableIn(await api.call('SYNO.Core.Upgrade.Server', 'check'));
  Future<SecurityScan> security() async =>
      SecurityScan.fromJson(await api.call('SYNO.Core.SecurityScan.Status', 'system_get'));
  Future<List<Certificate>> certificates() async =>
      jsonList((await api.call('SYNO.Core.Certificate.CRT', 'list'))['certificates'])
          .map(Certificate.fromJson)
          .toList();
  Future<List<DdnsRecord>> ddns() async => [
    for (final r in jsonList((await api.call('SYNO.Core.DDNS.Record', 'list'))['records']))
      if (r['enable'] == true) DdnsRecord.fromJson(r),
  ];
  Future<bool> quickConnect() async => (await api.call('SYNO.Core.QuickConnect', 'get'))['enabled'] == true;
  Future<int> shares() async => countIn(await api.call('SYNO.Core.Share', 'list'), 'shares');
  Future<List<Package>> packages() async => jsonList(
    (await api.call(
      'SYNO.Core.Package',
      'list',
      params: {
        'additional': ['status'],
      },
    ))['packages'],
  ).map(Package.fromJson).toList();

  /// Die Versionen, die Synologys Paket-Server anbietet (ohne Community-Quellen), je Paketkennung
  Future<Map<String, String>> offeredPackages() async => {
    for (final p in jsonList(
      (await api.call(
        'SYNO.Core.Package.Server',
        'list',
        params: {'blforcereload': false, 'blloadothers': false},
      ))['packages'],
    ))
      _id(p): _version(p),
  };
  Future<List<Connection>> connections() async =>
      jsonList((await api.call('SYNO.Core.CurrentConnection', 'list'))['items']).map(Connection.fromJson).toList();

  /// Weitere Abrufe, deren Antworten die App noch nicht kennt. Nur Methoden, die lesen: DSM führt
  /// auch eine schreibende Methode aus, wenn man sie ohne Angaben aufruft.
  static const _unexplored = [('SYNO.Core.Network', 'get'), ('SYNO.Core.Service', 'get'), ('SYNO.Backup.Task', 'list')];

  /// Ruft alles aus [_unexplored] zugleich auf, damit ein langsamer Abruf die anderen nicht aufhält.
  /// Die Antworten landen über [Api.onAnswer] in der Diagnose; [onStep] meldet jeden erledigten Abruf,
  /// zurück kommt je Abruf, woran er gescheitert ist.
  Future<Map<String, Object>> explore(void Function(int done, int total) onStep) async {
    final errors = <String, Object>{};
    var done = 0;
    onStep(0, _unexplored.length);
    await Future.wait([
      for (final (name, method) in _unexplored)
        api
            .call(name, method)
            .then<void>((_) {}, onError: (Object e) => errors['$name.$method'] = e)
            .whenComplete(() => onStep(++done, _unexplored.length)),
    ]);
    return errors;
  }

  // Neustart und Herunterfahren gibt es nur in Version 1 der Schnittstelle
  // S.M.A.R.T.: Werte, Stand des Tests und der Schnelltest selbst
  Future<SmartHealth> smartHealth(Disk d) async =>
      SmartHealth.fromJson(await api.call('SYNO.Storage.CGI.Smart', 'get_health_info', params: {'device': d.device}));
  Future<SmartTest> smartTest(Disk d) async =>
      SmartTest.fromJson(await api.call(_disk, 'get_smart_test_log', params: {'device': d.device}, maxVersion: 1));

  /// Startet den Schnelltest: das Laufwerk prüft sich etwa eine Minute lang selbst, Daten bleiben unberührt
  Future<void> startSmartTest(Disk d) =>
      api.call(_disk, 'do_smart_test', params: {'device': d.device, 'type': 'quick'}, maxVersion: 1);

  static const _disk = 'SYNO.Core.Storage.Disk';

  Future<void> reboot() => api.call(_system, 'reboot', maxVersion: 1);
  Future<void> shutdown() => api.call(_system, 'shutdown', params: {'local': true}, maxVersion: 1);
}

String _id(Json p) => '${p['id'] ?? ''}';
String _version(Json p) => '${p['version'] ?? ''}';
