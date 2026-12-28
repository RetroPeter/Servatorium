import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/nas.dart';
import 'api.dart';
import 'models.dart';
import 'repository.dart';
import 'server_url.dart';

/// Gespeicherte NAS-Geräte und die gerade geöffnete Verbindung. Die Oberfläche hört auf Änderungen.
class Session extends ChangeNotifier {
  Session._(this._prefs, this._secure);

  static const _serversKey = 'servers';

  final SharedPreferences _prefs;
  final FlutterSecureStorage _secure;

  List<Server> _servers = [];
  Nas? _nas;

  List<Server> get servers => List.unmodifiable(_servers);

  /// Die geöffnete NAS; ohne sie zeigt die App die Liste
  Nas? get nas => _nas;

  static String _passwordKey(String id) => 'password_$id';
  static String _deviceKey(String id) => 'device_$id';

  static Future<Session> load() async {
    final s = Session._(await SharedPreferences.getInstance(), const FlutterSecureStorage());
    final raw = s._prefs.getString(_serversKey);
    if (raw != null) s._servers = [for (final j in jsonList(jsonDecode(raw))) Server.fromJson(j)];
    return s;
  }

  Api _apiFor(String url, String id) => Api(
    url,
    onDevice: (device) => unawaited(_secure.write(key: _deviceKey(id), value: device)),
  );

  /// Prüft Adresse und Zugangsdaten, merkt sich die NAS und öffnet sie. Die Adresse wird erst
  /// gespeichert, wenn sich dort DSM ausgewiesen hat und die Anmeldung geklappt hat.
  /// Verlangt DSM einen Zwei-Faktor-Code, kommt `otp_required`; dann erneut mit [otp].
  Future<void> add(String address, String account, String password, {String? otp}) async {
    final url = await findServer(address, Api.infoPath, accept: Api.isDsm);
    final id = '${DateTime.now().microsecondsSinceEpoch}';
    final api = _apiFor(url, id);
    try {
      await api.login(Login(account, password), otp: otp);
    } on ApiException {
      // Ein gescheiterter Versuch hinterlässt nichts, auch keine Gerätekennung
      await _secure.delete(key: _deviceKey(id));
      rethrow;
    }
    final repo = Repository(api);
    final server = Server(id: id, name: (await repo.device()).model, url: url, account: account);
    await _secure.write(key: _passwordKey(id), value: password);
    _servers = [..._servers, server];
    await _store();
    _use(server, repo);
  }

  /// Öffnet eine gespeicherte NAS. Fragt DSM wieder nach einem Code, kommt `otp_required`.
  Future<void> open(Server server, {String? otp}) async {
    final password = await _secure.read(key: _passwordKey(server.id));
    if (password == null) throw ApiException('invalid_credentials');
    final api = _apiFor(server.url, server.id);
    await api.login(Login(server.account, password, await _secure.read(key: _deviceKey(server.id))), otp: otp);
    _use(server, Repository(api));
  }

  void _use(Server server, Repository repo) {
    _nas?.dispose();
    _nas = Nas(server, repo)..refresh();
    notifyListeners();
  }

  /// Zurück zur Liste. Die NAS bleibt gespeichert.
  Future<void> close() async {
    final nas = _nas;
    if (nas == null) return;
    _nas = null;
    notifyListeners();
    nas.dispose();
    await nas.repo.api.logout();
  }

  /// Vergisst die NAS samt Passwort und Gerätekennung.
  Future<void> remove(Server server) async {
    await _secure.delete(key: _passwordKey(server.id));
    await _secure.delete(key: _deviceKey(server.id));
    _servers = [
      for (final s in _servers)
        if (s.id != server.id) s,
    ];
    await _store();
    notifyListeners();
  }

  Future<void> _store() => _prefs.setString(_serversKey, jsonEncode([for (final s in _servers) s.toJson()]));
}
