import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:dio/dio.dart';

import 'api_exception.dart';
import 'server_url.dart';

export 'api_exception.dart';

typedef Json = Map<String, dynamic>;

/// Fehlt der Anmeldung nur noch der Zwei-Faktor-Code?
bool needsOtp(Object e) => e is ApiException && e.code == 'otp_required';

/// Zugangsdaten eines Kontos. Mit [deviceId] fragt DSM nach der ersten Anmeldung keinen Zwei-Faktor-Code mehr ab.
class Login {
  const Login(this.account, this.password, [this.deviceId]);

  final String account;
  final String password;
  final String? deviceId;
}

/// Wo eine Schnittstelle liegt und was sie versteht (Antwort von SYNO.API.Info)
class _Endpoint {
  const _Endpoint(this.path, this.minVersion, this.maxVersion, this.jsonParams);

  final String path;
  final int minVersion;
  final int maxVersion;

  /// Verlangt die Schnittstelle ihre Parameter als JSON (Texte in Anführungszeichen)?
  final bool jsonParams;

  static _Endpoint? parse(Object? raw) {
    if (raw case {'path': final String path, 'maxVersion': final num max}) {
      final min = raw['minVersion'];
      return _Endpoint(path, min is num ? min.toInt() : 1, max.toInt(), raw['requestFormat'] == 'JSON');
    }
    return null;
  }
}

/// Der einzige Weg zur NAS. Läuft die Sitzung ab, meldet sich die App selbst neu an,
/// und zwar nur einmal gleichzeitig, auch wenn viele Anfragen parallel scheitern.
class Api {
  Api(String baseUrl, {this.onDevice})
    : origin = baseUrl.replaceAll(RegExp(r'/+$'), ''),
      _dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 30),
          // Keine Umleitung von https auf http
          followRedirects: false,
          // DSM schickt JSON nicht immer mit passender Kennung; die App liest den Text selbst
          responseType: ResponseType.plain,
          contentType: Headers.formUrlEncodedContentType,
        ),
      );

  static const authApi = 'SYNO.API.Auth';

  /// Hier weist sich DSM aus, noch ohne Anmeldung
  static const infoPath = '/webapi/query.cgi?api=SYNO.API.Info&version=1&method=query&query=all';

  /// Unter diesem Namen trägt DSM die App als bekanntes Gerät ein
  static const deviceName = 'Servatorium';

  /// Adresse der NAS ohne Pfad
  final String origin;
  final Dio _dio;

  /// DSM hat der App eine Gerätekennung gegeben (nach einem Zwei-Faktor-Code)
  final void Function(String deviceId)? onDevice;

  /// Jede Antwort außer der Anmeldung, für die Diagnose-Seite; [call] ist „Schnittstelle.Methode v2“
  void Function(String call, Json answer)? onAnswer;

  Login? _login;
  String? _sid;
  String? _token;
  Future<void>? _signingIn;
  Future<Map<String, _Endpoint>>? _endpoints;

  /// „Schnittstelle.Methode“ → Version, in der die NAS die Methode zuletzt angenommen hat
  final _versions = <String, int>{};

  static Json? _decode(Object? body) {
    if (body is Map) return Json.from(body);
    if (body is! String) return null;
    try {
      final j = jsonDecode(body);
      return j is Map ? Json.from(j) : null;
    } on FormatException {
      return null;
    }
  }

  /// Meldet sich dort DSM? Andere Geräte und Dienste antworten unter diesem Pfad nicht so.
  static bool isDsm(Object? answer) {
    final j = _decode(answer);
    final data = j?['data'];
    return j?['success'] == true && data is Map && data[authApi] is Map;
  }

  /// Schnittstellen der NAS. Läuft vor der ersten Anfrage, damit Zugangsdaten nie an ein fremdes Gerät gehen.
  Future<Map<String, _Endpoint>> _known() async {
    try {
      return await (_endpoints ??= _loadEndpoints());
    } catch (_) {
      _endpoints = null;
      rethrow;
    }
  }

  Future<Map<String, _Endpoint>> _loadEndpoints() async {
    _requireAllowed();
    try {
      final r = await _dio.get<String>('$origin$infoPath');
      if (isDsm(r.data)) {
        final data = _decode(r.data)!['data'] as Map;
        return {for (final e in data.entries) '${e.key}': ?_Endpoint.parse(e.value)};
      }
    } on DioException catch (e) {
      if (!foreignAnswer(e)) throw _toApiException(e);
    }
    throw ApiException('wrong_server');
  }

  /// Gibt es diese Schnittstelle auf der NAS (z. B. nur mit installiertem Container Manager)?
  Future<bool> has(String api) async => (await _known()).containsKey(api);

  bool get signedIn => _sid != null;

  /// Meldet an. Verlangt DSM einen Zwei-Faktor-Code, kommt `otp_required`; dann erneut mit [otp].
  Future<void> login(Login login, {String? otp}) async {
    _login = login;
    _sid = null;
    _token = null;
    final data = await _send(authApi, 'login', {
      'account': login.account,
      'passwd': login.password,
      'format': 'sid',
      'enable_syno_token': 'yes',
      'enable_device_token': 'yes',
      'device_name': deviceName,
      'device_id': login.deviceId,
      'otp_code': otp,
    }, maxVersion: 6);
    final sid = data['sid'];
    if (sid is! String || sid.isEmpty) throw ApiException('wrong_server');
    _sid = sid;
    _token = data['synotoken'] as String?;
    // Version 6 nennt die Kennung `did`, Version 7 `device_id`
    final device = data['did'] ?? data['device_id'];
    if (device is String && device.isNotEmpty && device != login.deviceId) {
      _login = Login(login.account, login.password, device);
      onDevice?.call(device);
    }
  }

  Future<void> logout() async {
    if (_sid == null) return;
    try {
      await _send(authApi, 'logout', const {}, maxVersion: 6);
    } on ApiException {
      // Abmelden klappt auf dem Gerät auch ohne NAS
    }
    _sid = null;
    _token = null;
  }

  /// Ruft [method] von [api] auf und liefert den Inhalt von `data`.
  /// [maxVersion] begrenzt die Version, wenn eine Methode nur in einer älteren vorhanden ist.
  Future<Json> call(String api, String method, {Map<String, Object?> params = const {}, int? maxVersion}) async {
    try {
      return await _send(api, method, params, maxVersion: maxVersion);
    } on ApiException catch (e) {
      if (e.code != 'session_expired' || _login == null) rethrow;
      await (_signingIn ??= login(_login!).whenComplete(() => _signingIn = null));
      return _send(api, method, params, maxVersion: maxVersion);
    }
  }

  /// DSM führt je Version eine eigene Liste von Methoden. Kennt die neueste eine Methode nicht (103),
  /// kennt sie oft eine ältere; ausgeführt wurde bei 103 nichts, der nächste Versuch ist also gefahrlos.
  Future<Json> _send(String api, String method, Map<String, Object?> params, {int? maxVersion}) async {
    final endpoint = (await _known())[api];
    if (endpoint == null) throw ApiException('not_supported');
    final call = '$api.$method';
    var version = _versions[call] ?? math.min(maxVersion ?? endpoint.maxVersion, endpoint.maxVersion);
    while (true) {
      try {
        final data = await _post(endpoint, api, method, version, params);
        _versions[call] = version;
        return data;
      } on ApiException catch (e) {
        if (e.status != 103 || version <= endpoint.minVersion) rethrow;
        version--;
      }
    }
  }

  Future<Json> _post(_Endpoint endpoint, String api, String method, int version, Map<String, Object?> params) async {
    final isAuth = api == authApi;
    // Alles im Rumpf der Anfrage: Passwort und Sitzung stehen nie in der Adresse
    final body = <String, String>{
      'api': api,
      'version': '$version',
      'method': method,
      for (final e in params.entries)
        if (e.value != null) e.key: endpoint.jsonParams ? jsonEncode(e.value) : '${e.value}',
      '_sid': ?_sid,
    };
    _requireAllowed();
    final Response<String> r;
    try {
      r = await _dio.post<String>(
        '$origin/webapi/${endpoint.path}',
        data: body,
        options: Options(headers: {'X-SYNO-TOKEN': ?_token}),
      );
    } on DioException catch (e) {
      throw _toApiException(e);
    }
    final answer = _decode(r.data);
    if (answer == null) throw ApiException('wrong_server');
    if (!isAuth) onAnswer?.call('$api.$method v$version', answer);
    if (answer['success'] == true) {
      // Manche Methoden antworten mit einer Liste statt mit benannten Werten; sie steht dann unter „list“
      return switch (answer['data']) {
        final Map m => Json.from(m),
        final List l => {'list': l},
        _ => <String, dynamic>{},
      };
    }
    final error = answer['error'];
    final code = error is Map && error['code'] is num ? (error['code'] as num).toInt() : 100;
    throw ApiException(isAuth ? _authCode(code) : _callCode(code), code, answer);
  }

  void _requireAllowed() {
    if (!serverAllowed(origin)) throw ApiException('https_required');
  }

  static String _authCode(int code) => switch (code) {
    400 => 'invalid_credentials',
    401 => 'account_disabled',
    402 => 'forbidden',
    403 => 'otp_required',
    404 => 'otp_wrong',
    406 => 'otp_enforced',
    407 => 'blocked',
    408 || 409 || 410 => 'password_expired',
    _ => 'dsm_$code',
  };

  static String _callCode(int code) => switch (code) {
    102 || 103 || 104 => 'not_supported',
    105 => 'forbidden',
    106 || 107 || 119 => 'session_expired',
    _ => 'dsm_$code',
  };

  static ApiException _toApiException(DioException e) {
    if (e.error case final ApiException own) return own;
    if (untrustedCertificate(e)) return ApiException('certificate_untrusted');
    if (e.response == null) return ApiException('network');
    return ApiException('http_${e.response!.statusCode}', e.response!.statusCode);
  }
}
