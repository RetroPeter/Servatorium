import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/models.dart';
import '../core/scope.dart';
import '../data/nas.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme.dart';
import '../widgets/common.dart';
import 'containers_page.dart';
import 'diagnose_page.dart';
import 'logs_page.dart';
import 'overview_page.dart';
import 'storage_page.dart';

/// Rahmen der geöffneten NAS: Kopfzeile, die vier Bereiche und die Leiste mit den Bereichen, auf dem
/// Telefon unten, auf dem Tablet im Querformat links.
class Shell extends StatefulWidget {
  const Shell({super.key, required this.nas});

  final Nas nas;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  static const _storage = 1;
  static const _services = 2;

  int _tab = 0;

  /// Der Weg hierher, für „Zurück“. Jeder Bereich steht höchstens einmal darin, damit der Weg zur
  /// Liste der Server kurz bleibt.
  final _trail = <int>[];

  /// Kennung des Laufwerks, das im Bereich „Speicher“ rechts steht (nur in der breiten Ansicht)
  String? _disk;

  void _go(int tab) {
    if (tab == _tab) return;
    setState(() {
      _trail
        ..remove(tab)
        ..add(_tab);
      _tab = tab;
    });
  }

  /// Vom Gerätebild zum Laufwerk: in den Bereich „Speicher“ und darauf die Seite des Laufwerks, damit
  /// „Zurück“ erst zur Liste der Laufwerke führt und dann hierher
  void _openDisk(Disk disk) {
    if (isWide(context)) {
      // Breit steht das Laufwerk rechts neben der Liste, ohne eigene Seite
      setState(() => _disk = disk.id);
      _go(_storage);
      return;
    }
    _go(_storage);
    openDrive(context, widget.nas, disk);
  }

  /// Einen Schritt zurück; am Anfang des Wegs zur Liste der Server
  void _back() {
    if (_trail.isEmpty) {
      unawaited(context.session.close());
    } else {
      setState(() => _tab = _trail.removeLast());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final nas = widget.nas;
    final tabs = [
      (Icons.dns_outlined, l.tabDevice),
      (Icons.album_outlined, l.tabStorage),
      (Icons.widgets_outlined, l.tabServices),
      (Icons.receipt_long_outlined, l.tabLogs),
    ];
    return PopScope(
      // Zurück geht einen Schritt und zuletzt zur Liste der Server, nicht aus der App
      canPop: false,
      onPopInvokedWithResult: (_, _) => _back(),
      child: ListenableBuilder(
        listenable: nas,
        builder: (context, _) {
          final wide = isWide(context);
          final storage = nas.storage;
          final bar = AppBar(
            leading: BackButton(onPressed: _back),
            titleSpacing: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nas.server.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                Text(
                  nas.device?.version ?? nas.server.host,
                  style: const TextStyle(fontFamily: mono, fontSize: 12, color: Pal.muted),
                ),
              ],
            ),
            actions: [
              // Auf dem Telefon steht der Zustand über dem Gerätebild, breit in der Kopfzeile
              if (wide && storage != null)
                StateText(storage.healthy ? l.allGood : l.problem, on: true, color: storage.healthy ? Pal.ok : Pal.bad),
              IconButton(
                onPressed: () =>
                    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => DiagnosePage(nas: nas))),
                tooltip: l.diagnosis,
                icon: const Icon(Icons.bug_report_outlined),
              ),
            ],
          );
          final page = switch (_tab) {
            0 => OverviewPage(nas: nas, onDisk: _openDisk, onContainers: () => _go(_services)),
            _storage => StoragePage(nas: nas, selected: _disk, onSelect: (d) => setState(() => _disk = d.id)),
            _services => ContainersPage(nas: nas),
            _ => LogsPage(nas: nas),
          };
          if (!wide) {
            return Scaffold(
              appBar: bar,
              body: page,
              bottomNavigationBar: _Tabs(tabs: tabs, active: _tab, onTap: _go),
            );
          }
          return Scaffold(
            body: Row(
              children: [
                _Rail(tabs: tabs, active: _tab, onTap: _go),
                Expanded(
                  child: Scaffold(appBar: bar, body: page),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Leiste links auf dem Tablet: oben das App-Symbol, darunter die Bereiche
class _Rail extends StatelessWidget {
  const _Rail({required this.tabs, required this.active, required this.onTap});

  final List<(IconData, String)> tabs;
  final int active;
  final void Function(int index) onTap;

  @override
  Widget build(BuildContext context) => Container(
    width: 96,
    decoration: const BoxDecoration(
      color: Pal.card,
      border: Border(right: BorderSide(color: Pal.line)),
    ),
    child: SafeArea(
      right: false,
      child: Column(
        children: [
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset('assets/icon/app_icon.png', width: 44, height: 44, excludeFromSemantics: true),
          ),
          const SizedBox(height: 24),
          for (final (i, (icon, label)) in tabs.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Semantics(
                button: true,
                selected: i == active,
                child: Material(
                  color: i == active ? Pal.line : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: SizedBox(
                      width: 80,
                      height: 72,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon, size: 26, color: i == active ? Pal.text : Pal.muted),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: i == active ? FontWeight.w600 : FontWeight.w400,
                                color: i == active ? Pal.text : Pal.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Leiste unten: je Bereich ein Symbol mit Wort. Der aktive Bereich ist hell, fett und trägt einen Strich.
class _Tabs extends StatelessWidget {
  const _Tabs({required this.tabs, required this.active, required this.onTap});

  final List<(IconData, String)> tabs;
  final int active;
  final void Function(int index) onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Pal.card,
    child: SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Pal.line)),
        ),
        child: Row(
          children: [
            for (final (i, (icon, label)) in tabs.indexed)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == active,
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: SizedBox(
                      height: 72,
                      child: Column(
                        children: [
                          Container(height: 2, color: i == active ? Pal.text : Colors.transparent),
                          const Spacer(),
                          Icon(icon, size: 26, color: i == active ? Pal.text : Pal.muted),
                          const SizedBox(height: 4),
                          // Auf schmalen Geräten schrumpft das Wort, statt umzubrechen
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: i == active ? FontWeight.w600 : FontWeight.w400,
                                color: i == active ? Pal.text : Pal.muted,
                              ),
                            ),
                          ),
                          const Spacer(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
