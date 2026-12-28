import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/models.dart';
import '../core/repository.dart';

/// Die Abschnitte, die getrennt geladen werden
enum Part {
  device,
  utilization,
  storage,
  containers,
  tasks,
  users,
  logs,
  system,
  status,
  fan,
  ups,
  external,
  links,
  projects,
  update,
  security,
  certificates,
  ddns,
  quickConnect,
  shares,
  packages,
  packageUpdates,
  connections,
}

/// Der zuletzt gelesene Zustand der geöffneten NAS. Jeder Abschnitt lädt für sich: Scheitert einer,
/// bleiben die anderen stehen, und sein Fehler steht in [errors] statt still zu verschwinden.
class Nas extends ChangeNotifier {
  Nas(this.server, this.repo) {
    repo.api.onAnswer = (call, answer) => _answers[call] = answer;
    // Die Auslastung ändert sich ständig, alles andere lädt beim Öffnen und auf Wunsch
    _every = Timer.periodic(const Duration(seconds: 10), (_) => unawaited(_loadUtilization()));
  }

  final Server server;
  final Repository repo;

  DeviceInfo? device;
  Utilization? utilization;
  Storage? storage;
  List<NasContainer>? containers;
  List<Task>? tasks;
  List<User>? users;
  Logs? logs;
  SystemInfo? system;
  SystemStatus? status;
  String? fanMode;
  Ups? ups;
  External? external;
  List<Link>? links;
  List<Project>? projects;
  bool? updateAvailable;
  SecurityScan? security;
  List<Certificate>? certificates;
  List<DdnsRecord>? ddns;
  bool? quickConnect;
  int? shares;
  List<Package>? packages;
  Map<String, String>? offeredPackages;

  /// Pakete, die Synologys Paket-Server neuer anbietet
  int? get packageUpdates => switch ((packages, offeredPackages)) {
    (final installed?, final offered?) => updatesFor(installed, offered),
    _ => null,
  };
  List<Connection>? connections;

  /// Die Auslastung seit dem Öffnen, höchstens die letzte Viertelstunde: DSM liefert nur den Augenblick,
  /// den Verlauf sammelt die App selbst
  final history = <Utilization>[];
  static const historyLength = 90;

  /// Abschnitt → Fehler des letzten Versuchs
  final errors = <Part, Object>{};

  final _answers = <String, Json>{};
  Timer? _every;
  bool _disposed = false;

  Future<void> refresh() => Future.wait([
    _load(Part.device, () async => device = await repo.device()),
    _loadUtilization(),
    _load(Part.storage, () async => storage = await repo.storage()),
    loadContainers(),
    _load(Part.tasks, () async => tasks = await repo.tasks()),
    _load(Part.users, () async => users = await repo.users()),
    _load(Part.logs, () async => logs = await repo.logs()),
    _load(Part.system, () async => system = await repo.system()),
    _load(Part.status, () async => status = await repo.status()),
    _load(Part.fan, () async => fanMode = await repo.fanMode()),
    _load(Part.ups, () async => ups = await repo.ups()),
    _load(Part.external, () async => external = await repo.external()),
    _load(Part.links, () async => links = await repo.links()),
    _load(Part.projects, () async => projects = await repo.projects()),
    _load(Part.update, () async => updateAvailable = await repo.updateAvailable()),
    _load(Part.security, () async => security = await repo.security()),
    _load(Part.certificates, () async => certificates = await repo.certificates()),
    _load(Part.ddns, () async => ddns = await repo.ddns()),
    _load(Part.quickConnect, () async => quickConnect = await repo.quickConnect()),
    _load(Part.shares, () async => shares = await repo.shares()),
    _load(Part.packages, () async => packages = await repo.packages()),
    _load(Part.packageUpdates, () async => offeredPackages = await repo.offeredPackages()),
    _load(Part.connections, () async => connections = await repo.connections()),
  ]);

  Future<void> _loadUtilization() => _load(Part.utilization, () async {
    final u = utilization = await repo.utilization();
    history.add(u);
    if (history.length > historyLength) history.removeAt(0);
  });

  Future<void> loadContainers() => _load(Part.containers, () async => containers = await repo.containers());

  Future<void> _load(Part part, Future<void> Function() load) async {
    try {
      await load();
      errors.remove(part);
    } catch (e) {
      // Auch eine Antwort in unerwarteter Form landet hier und wird angezeigt
      errors[part] = e;
    }
    if (!_disposed) notifyListeners();
  }

  /// Woran die Abrufe der Erkundung gescheitert sind; leer, solange sie nicht lief
  var _explored = <String, Object>{};

  /// Läuft die Erkundung: erledigte und alle Abrufe
  (int, int)? exploring;

  /// Fragt die NAS nach weiteren Angaben, die die App noch nicht anzeigt. Die Antworten stehen
  /// danach in der Diagnose.
  Future<void> explore() async {
    _explored = await repo.explore((done, total) {
      exploring = (done, total);
      if (!_disposed) notifyListeners();
    });
    exploring = null;
    if (!_disposed) notifyListeners();
  }

  /// Die letzten Antworten der NAS als Text, zum Weitergeben bei Fehlern. Seriennummern,
  /// Hardware-Adressen, Netzadressen und Kennungen sind unkenntlich gemacht.
  String diagnosis() => const JsonEncoder.withIndent(' ').convert({
    'errors': {for (final e in errors.entries) e.key.name: '${e.value}'},
    // Wer mitten in der Erkundung kopiert, sieht es dem Text an
    if (exploring case (final done, final total)) 'explore_running': '$done/$total',
    if (_explored.isNotEmpty) 'explore_errors': {for (final e in _explored.entries) e.key: '${e.value}'},
    'answers': masked({
      for (final a in _answers.entries)
        a.key: a.key.startsWith(Repository.logApi) ? _withoutLogTexts(a.value) : a.value,
    }),
  });

  /// Vom Protokoll reichen drei Einträge ohne Wortlaut: Die Texte nennen Adressen, Namen und Dienste.
  static Json _withoutLogTexts(Json answer) {
    final data = answer['data'];
    if (data is! Map || data['items'] is! List) return answer;
    return {
      ...answer,
      'data': {
        ...data,
        'items': [
          for (final item in (data['items'] as List).take(3))
            if (item is Map) {...item, 'descr': '***'},
        ],
      },
    };
  }

  @override
  void dispose() {
    _disposed = true;
    _every?.cancel();
    repo.api.onAnswer = null;
    super.dispose();
  }
}

/// Ersetzt Werte, die ein Gerät, ein Konto oder einen Rechnernamen kennzeichnen, durch Sterne, ebenso
/// Netz- und E-Mail-Adressen in Texten. Listen und Gruppen bleiben stehen, damit ihr Aufbau lesbar ist;
/// eine Liste bloßer Werte (etwa die Namen in einem Zertifikat) wird als Ganzes ersetzt.
/// Was unter einem solchen Namen stand, verschwindet auch überall sonst, wo derselbe Text noch einmal vorkommt.
Object? masked(Object? value) {
  final secrets = <String>{};
  _collect(value, secrets);
  // Längere zuerst, damit „*.nas.example.org“ nicht als Rest stehen bleibt
  return _mask(value, secrets.toList()..sort((a, b) => b.length.compareTo(a.length)));
}

void _collect(Object? value, Set<String> secrets) {
  if (value is List) {
    for (final e in value) {
      _collect(e, secrets);
    }
  } else if (value is Map) {
    for (final e in value.entries) {
      if (!_identifying.hasMatch('${e.key}') || !_plain(e.value)) {
        _collect(e.value, secrets);
        continue;
      }
      // Kurze Werte wie „1“ kämen überall vor und würden den Text unlesbar machen
      secrets.addAll([
        for (final v in e.value is List ? e.value as List : [e.value])
          if (v is String && v.length >= 5) v,
      ]);
    }
  }
}

Object? _mask(Object? value, List<String> secrets) => switch (value) {
  Map m => {
    for (final e in m.entries)
      e.key: _identifying.hasMatch('${e.key}') && _plain(e.value) ? '***' : _mask(e.value, secrets),
  },
  List l => [for (final e in l) _mask(e, secrets)],
  String s => secrets.fold(s, (text, secret) => text.replaceAll(secret, '***')).replaceAll(_address, '***'),
  _ => value,
};

bool _plain(Object? value) => value is! Map && !(value is List && value.any((e) => e is Map || e is List));

final _identifying = RegExp(
  r'serial|mac(?!hine)|uuid|unique|token|passw|^sn$|wwn|hostname|^host$|ddns|account|username|common_name|sub_alt_name|^did$',
  caseSensitive: false,
);

// IPv4, IPv6 (mindestens vier Gruppen, damit Uhrzeiten wie 18:53:59 stehen bleiben) und E-Mail-Adressen
final _address = RegExp(
  r'\b\d{1,3}(\.\d{1,3}){3}\b|\b[0-9a-fA-F]{1,4}(:[0-9a-fA-F]{0,4}){3,7}\b|[\w.+-]+@[\w-]+(\.[\w-]+)+',
);
