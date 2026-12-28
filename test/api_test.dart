import 'dart:convert';
import 'dart:io';

import 'package:servatorium/core/api.dart';
import 'package:servatorium/core/repository.dart';
import 'package:servatorium/core/server_url.dart';
import 'package:flutter_test/flutter_test.dart';

typedef Form = Map<String, String>;

const _apis = {
  'SYNO.API.Auth': {'path': 'entry.cgi', 'minVersion': 1, 'maxVersion': 7},
  'SYNO.DSM.Info': {'path': 'entry.cgi', 'minVersion': 1, 'maxVersion': 2},
  'SYNO.Core.System': {'path': 'entry.cgi', 'minVersion': 1, 'maxVersion': 3},
  'SYNO.Core.TaskScheduler': {'path': 'entry.cgi', 'minVersion': 1, 'maxVersion': 4},
  'SYNO.Core.Network.Interface': {'path': 'entry.cgi', 'minVersion': 1, 'maxVersion': 1},
  'SYNO.Docker.Container': {'path': 'entry.cgi', 'minVersion': 1, 'maxVersion': 1, 'requestFormat': 'JSON'},
};

Json ok([Json data = const {}]) => {'success': true, 'data': data};
Json fail(int code) => {
  'success': false,
  'error': {'code': code},
};

/// Eine NAS zum Testen: weist sich wie DSM aus und beantwortet Aufrufe mit [answer].
class FakeDsm {
  FakeDsm._(this._server);

  final HttpServer _server;

  /// Alle Aufrufe in Reihenfolge, die Anmeldung eingeschlossen
  final forms = <Form>[];

  /// Adressen aller Anfragen samt Zusatz hinter dem Fragezeichen
  final uris = <String>[];
  final tokens = <String?>[];
  Json Function(Form form) answer = (_) => ok();

  String get url => 'http://127.0.0.1:${_server.port}';
  Iterable<Form> calls(String api, String method) => forms.where((f) => f['api'] == api && f['method'] == method);

  static Future<FakeDsm> start() async {
    final dsm = FakeDsm._(await HttpServer.bind('127.0.0.1', 0));
    dsm._server.listen((r) async {
      dsm.uris.add('${r.uri}');
      final body = await utf8.decodeStream(r);
      Json reply = ok(_apis);
      if (r.method == 'POST') {
        final form = Uri.splitQueryString(body);
        dsm.forms.add(form);
        dsm.tokens.add(r.headers.value('x-syno-token'));
        reply = dsm.answer(form);
      }
      // DSM kennzeichnet JSON nicht immer als solches
      r.response
        ..headers.contentType = ContentType.text
        ..write(jsonEncode(reply));
      await r.response.close();
    });
    addTearDown(() => dsm._server.close(force: true));
    return dsm;
  }
}

Matcher code(String c) => throwsA(isA<ApiException>().having((e) => e.code, 'code', c));

void main() {
  test('Nur DSM wird angenommen, vorher gehen keine Zugangsdaten raus', () async {
    final seen = <String>[];
    for (final (status, body) in [
      (200, '{"name":"Cartarium Server","version":"1.0.12"}'),
      (200, '{"success":true,"data":{}}'),
      (200, '{"success":false,"error":{"code":102}}'),
      (200, '[]'),
      (200, 'kaputt'),
      (200, '<html></html>'),
      (301, ''),
      (404, '{}'),
    ]) {
      final s = await HttpServer.bind('127.0.0.1', 0);
      addTearDown(() => s.close(force: true));
      s.listen((r) async {
        seen.add('${r.method} ${r.uri.path}');
        await r.drain<void>();
        r.response
          ..statusCode = status
          ..write(body);
        await r.response.close();
      });
      final url = 'http://127.0.0.1:${s.port}';
      final reason = '$status $body';
      // Die Adresssuche gibt auch eine fremde Adresse zurück; den falschen Server meldet erst die Verbindung
      expect(await findServer(url, Api.infoPath, accept: Api.isDsm), url);
      await expectLater(Api(url).login(const Login('admin', 'geheim')), code('wrong_server'), reason: reason);
      await expectLater(Api(url).call('SYNO.DSM.Info', 'getinfo'), code('wrong_server'), reason: reason);
    }
    expect(seen.toSet(), {'GET /webapi/query.cgi'});

    final dsm = await FakeDsm.start();
    expect(await findServer(dsm.url.substring(7), Api.infoPath, accept: Api.isDsm), dsm.url);
  });

  test('Anmeldung: Passwort nur im Rumpf, Sitzung und Token gehen bei jedem Aufruf mit', () async {
    final dsm = await FakeDsm.start()
      ..answer = (f) => f['method'] == 'login'
          ? ok({'sid': 'sitzung', 'synotoken': 'tok', 'did': 'geraet'})
          : ok({'model': 'DS2419+'});
    final devices = <String>[];
    final api = Api('${dsm.url}/', onDevice: devices.add);
    await api.login(const Login('admin', 'geh&eim'));
    final login = dsm.forms.single;
    // Version 7 bietet die NAS an, die App bleibt bei 6
    expect(login, containsPair('version', '6'));
    expect(login, containsPair('passwd', 'geh&eim'));
    expect(login.keys, isNot(contains('otp_code')));
    expect(login.keys, isNot(contains('_sid')));
    expect(devices, ['geraet']);

    expect((await Repository(api).device()).model, 'DS2419+');
    expect(dsm.forms.last, allOf(containsPair('_sid', 'sitzung'), containsPair('version', '2')));
    expect(dsm.tokens.last, 'tok');
    expect(dsm.uris.join(), isNot(anyOf(contains('geh'), contains('sitzung'), contains('admin'))));
  });

  test('Zwei-Faktor-Code und Fehler der Anmeldung', () async {
    final dsm = await FakeDsm.start();
    final api = Api(dsm.url);
    for (final (dsmCode, own) in [
      (400, 'invalid_credentials'),
      (401, 'account_disabled'),
      (402, 'forbidden'),
      (404, 'otp_wrong'),
      (406, 'otp_enforced'),
      (407, 'blocked'),
      (409, 'password_expired'),
      (999, 'dsm_999'),
    ]) {
      dsm.answer = (_) => fail(dsmCode);
      await expectLater(api.login(const Login('admin', 'x')), code(own));
      expect(api.signedIn, isFalse);
    }

    dsm.answer = (f) => f['otp_code'] == '123456' ? ok({'sid': 's', 'device_id': 'g7'}) : fail(403);
    final devices = <String>[];
    final withCode = Api(dsm.url, onDevice: devices.add);
    await expectLater(withCode.login(const Login('admin', 'x')), code('otp_required'));
    await withCode.login(const Login('admin', 'x'), otp: '123456');
    expect(withCode.signedIn, isTrue);
    expect(devices, ['g7']);

    // Mit bekannter Kennung meldet die App sie mit und speichert sie nicht noch einmal
    dsm.answer = (_) => ok({'sid': 's', 'did': 'g7'});
    await withCode.login(const Login('admin', 'x', 'g7'));
    expect(dsm.forms.last, containsPair('device_id', 'g7'));
    expect(devices, ['g7']);
  });

  test('Abgelaufene Sitzung: einmal neu anmelden, auch bei mehreren Aufrufen zugleich', () async {
    var logins = 0;
    final dsm = await FakeDsm.start()
      ..answer = (f) {
        if (f['method'] == 'login') return ok({'sid': 'sitzung${++logins}'});
        return f['_sid'] == 'sitzung1' ? fail(119) : ok({'model': 'DS'});
      };
    final api = Api(dsm.url);
    await api.login(const Login('admin', 'x'));
    final repo = Repository(api);
    final answers = await Future.wait([repo.device(), repo.device(), repo.device()]);
    expect(answers.map((d) => d.model), ['DS', 'DS', 'DS']);
    expect(logins, 2);

    // Bleibt die Sitzung ungültig, endet es mit dem Fehler statt in einer Schleife
    dsm.answer = (f) => f['method'] == 'login' ? ok({'sid': 's'}) : fail(106);
    await expectLater(repo.device(), code('session_expired'));
  });

  test('Parameter, Versionen und Fehler der Aufrufe', () async {
    final dsm = await FakeDsm.start()
      ..answer = (f) => f['method'] == 'login' ? ok({'sid': 's'}) : ok();
    final api = Api(dsm.url);
    await api.login(const Login('admin', 'x'));
    final repo = Repository(api);

    // Der Container Manager verlangt Texte in Anführungszeichen
    await repo.setContainer('pi hole', run: true);
    expect(dsm.calls(Repository.docker, 'start').single, containsPair('name', '"pi hole"'));
    await repo.setContainer('pi hole', run: false);
    expect(dsm.calls(Repository.docker, 'stop').single, containsPair('name', '"pi hole"'));

    // Neustart und Herunterfahren nur in Version 1, obwohl die NAS 3 anbietet
    await repo.reboot();
    await repo.shutdown();
    expect(dsm.calls('SYNO.Core.System', 'reboot').single, containsPair('version', '1'));
    expect(
      dsm.calls('SYNO.Core.System', 'shutdown').single,
      allOf(containsPair('version', '1'), containsPair('local', 'true')),
    );

    await expectLater(repo.storage(), code('not_supported'));
    expect(await api.has(Repository.docker), isTrue);
    expect(await api.has('SYNO.Storage.CGI.Storage'), isFalse);
    for (final (dsmCode, own) in [(103, 'not_supported'), (105, 'forbidden'), (117, 'dsm_117')]) {
      dsm.answer = (_) => fail(dsmCode);
      await expectLater(repo.reboot(), code(own));
    }

    // Die Diagnose bekommt jede Antwort außer der Anmeldung
    final heard = <String>[];
    api.onAnswer = (call, _) => heard.add(call);
    dsm.answer = (f) => f['method'] == 'login' ? ok({'sid': 's'}) : fail(105);
    await api.login(const Login('admin', 'x'));
    await expectLater(repo.device(), code('forbidden'));
    expect(heard, ['SYNO.DSM.Info.getinfo v2']);
  });

  test('Kennt die neueste Version eine Methode nicht, nimmt die App eine ältere und merkt sie sich', () async {
    const tasks = 'SYNO.Core.TaskScheduler';
    final dsm = await FakeDsm.start()
      ..answer = (f) {
        if (f['method'] == 'login') return ok({'sid': 's'});
        if (f['api'] != tasks) return fail(103);
        return f['version'] == '2'
            ? ok({
                'tasks': [
                  {'name': 'Sicherung', 'enable': true},
                ],
              })
            : fail(103);
      };
    final api = Api(dsm.url);
    await api.login(const Login('admin', 'x'));
    final repo = Repository(api);
    expect((await repo.tasks()).single.name, 'Sicherung');
    expect(dsm.calls(tasks, 'list').map((f) => f['version']), ['4', '3', '2']);
    await repo.tasks();
    expect(dsm.calls(tasks, 'list').map((f) => f['version']), ['4', '3', '2', '2']);

    // Keine Version kennt die Methode: nach der ältesten ist Schluss
    await expectLater(repo.device(), code('not_supported'));
    expect(dsm.calls('SYNO.DSM.Info', 'getinfo').map((f) => f['version']), ['2', '1']);
  });

  test('Erkundung: alle Abrufe laufen zugleich, jeder meldet sich, Fehler werden gesammelt', () async {
    final dsm = await FakeDsm.start()
      ..answer = (f) => f['method'] == 'login' ? ok({'sid': 's'}) : fail(105);
    final api = Api(dsm.url);
    await api.login(const Login('admin', 'x'));
    final steps = <(int, int)>[];
    final errors = await Repository(api).explore((done, total) => steps.add((done, total)));
    // Die Test-NAS kennt keine dieser Schnittstellen: nichts wird gesendet, alles ist als Fehler vermerkt
    expect(dsm.forms, hasLength(1));
    expect(errors.keys, contains('SYNO.Backup.Task.list'));
    expect(errors.values.map((e) => (e as ApiException).code).toSet(), {'not_supported'});
    expect(steps.first.$1, 0);
    expect(steps.last, (errors.length, errors.length));
  });

  test('Anschlüsse: DSM antwortet mit einer Liste statt mit benannten Werten', () async {
    final dsm = await FakeDsm.start()
      ..answer = (f) => f['method'] == 'login'
          ? ok({'sid': 's'})
          : {
              'success': true,
              'data': [
                {'ifname': 'eth0', 'speed': 1000, 'status': 'connected', 'type': 'lan'},
                {'ifname': 'eth1', 'speed': -1, 'status': 'disconnected', 'type': 'lan'},
                {'ifname': 'pppoe', 'speed': 0, 'status': 'disconnected', 'type': 'pppoe'},
              ],
            };
    final api = Api(dsm.url);
    await api.login(const Login('admin', 'x'));
    final links = await Repository(api).links();
    expect(links.map((k) => (k.label, k.number, k.connected, k.speed)), [
      ('LAN 1', 1, true, 1000),
      ('LAN 2', 2, false, -1),
      ('pppoe', null, false, 0),
    ]);
  });

  test('Nichts geht unverschlüsselt ins Internet', () async {
    final api = Api('http://nas.example.de:5000');
    await expectLater(api.login(const Login('admin', 'x')), code('https_required'));
    await expectLater(api.call('SYNO.DSM.Info', 'getinfo'), code('https_required'));
  });
}
