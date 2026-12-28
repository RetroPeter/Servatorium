import 'dart:convert';
import 'dart:io';

import 'package:servatorium/core/server_url.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Gemeinsame Testadressen (in allen Projekten dieselbe Datei)', () {
    final list = jsonDecode(File('testdata/server-addresses.json').readAsStringSync()) as Map<String, dynamic>;
    for (final Map<String, dynamic> c in list['hosts'] as List) {
      expect(isLocalHost(c['host'] as String), c['local'], reason: 'host "${c['host']}"');
    }
    for (final Map<String, dynamic> c in list['urls'] as List) {
      expect(serverAllowed(c['url'] as String), c['allowed'], reason: 'url "${c['url']}"');
    }
    for (final Map<String, dynamic> c in list['candidates'] as List) {
      expect(serverCandidates(c['input'] as String), c['urls'], reason: 'input "${c['input']}"');
    }
  });

  test('Ohne Angabe erst https, dann http; Angaben bleiben', () {
    expect(serverCandidates(' 192.168.1.10:5000/ '), ['https://192.168.1.10:5000', 'http://192.168.1.10:5000']);
    expect(serverCandidates('nas.example.de'), ['https://nas.example.de']);
    expect(serverCandidates('http://192.168.1.10:5000'), ['http://192.168.1.10:5000']);
    expect(serverCandidates('  '), isEmpty);
  });
}
