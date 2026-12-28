import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/models.dart';
import '../data/nas.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme.dart';
import '../widgets/common.dart';
import '../widgets/sparkline.dart';
import 'overview_parts.dart';
import 'system_page.dart';

/// Karten der Startseite, die Telefon und Tablet gleich zeigen

/// CPU, RAM und Netzwerk als Verlauf seit dem Öffnen
class HistoryCard extends StatelessWidget {
  const HistoryCard({super.key, required this.nas});

  final Nas nas;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final locale = l.localeName;
    final h = nas.history;
    final u = nas.utilization;
    Widget line(
      String label,
      String? value,
      List<double> trace, {
      Color color = Pal.text,
      double floor = 10,
      bool first = false,
    }) => Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: first ? null : const Border(top: BorderSide(color: Pal.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label, style: const TextStyle(fontSize: 13, color: Pal.muted)),
              ),
              if (value != null) Text(value, style: const TextStyle(fontFamily: mono, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 6),
          Sparkline(trace, color: color, floor: floor),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(l.history, trailing: h.length < Nas.historyLength ? l.historySinceOpen : l.historyQuarter),
        const SizedBox(height: 10),
        sectionOr(
          nas.errors[Part.utilization],
          u,
          (u) => Panel(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Column(
              children: [
                line(l.cpu, l.cpuPeak(u.cpu, h.fold(u.cpu, (m, x) => x.cpu > m ? x.cpu : m)), [
                  for (final x in h) x.cpu.toDouble(),
                ], first: true),
                line(
                  l.ram,
                  u.memorySize == 0 ? '${u.memory} %' : l.ramOf(u.memory, formatBytes(u.memorySize, locale, digits: 0)),
                  [for (final x in h) x.memory.toDouble()],
                ),
                line(
                  l.network,
                  '↑ ${formatRate(u.tx, locale)}  ↓ ${formatRate(u.rx, locale)}',
                  [for (final x in h) x.rx.toDouble()],
                  color: Pal.down,
                  floor: 1024,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Die neuesten Warnungen und Fehler aus dem Protokoll, ohne sie die neuesten Einträge
class MessagesCard extends StatelessWidget {
  const MessagesCard({super.key, required this.nas});

  final Nas nas;

  static const _count = 5;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final entries = nas.logs?.entries;
    final errors = entries?.where((e) => e.level == LogLevel.error).length ?? 0;
    final warnings = entries?.where((e) => e.level == LogLevel.warning).length ?? 0;
    final marks = {
      LogLevel.info: (Pal.muted, l.levelInfo),
      LogLevel.warning: (Pal.warn, l.levelWarning),
      LogLevel.error: (Pal.bad, l.levelError),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(
          l.messages,
          trailing: entries == null
              ? null
              : (errors + warnings == 0 ? l.messagesNone : l.messagesSummary(errors, warnings)),
        ),
        const SizedBox(height: 10),
        sectionOr(nas.errors[Part.logs], nas.logs, (logs) {
          final shown = logs.highlights(_count);
          if (shown.isEmpty) return EmptyState(icon: Icons.inbox_outlined, title: l.noEntries);
          return Panel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, e) in shown.indexed)
                  PanelRow(
                    first: i == 0,
                    leading: Led(marks[e.level]!.$1, square: e.level != LogLevel.info),
                    title: Text(
                      e.text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14),
                    ),
                    detail: [e.type, e.time].where((t) => t.isNotEmpty).join(' · '),
                    trailing: Text(marks[e.level]!.$2, style: TextStyle(fontSize: 12, color: marks[e.level]!.$1)),
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

/// Update, Sicherheitsberater, Zertifikat, Erreichbarkeit und Ausstattung; darunter die Wege zu „Pakete“ und „System“
class SecurityCard extends StatelessWidget {
  const SecurityCard({super.key, required this.nas});

  final Nas nas;

  /// Fehlt eine Antwort wegen eines Fehlers, steht das in der Zeile statt dass sie verschwindet
  (String, Color?)? _value(L l, Part part, (String, Color?)? Function() read) =>
      nas.errors[part] != null ? (l.unavailable, Pal.muted) : read();

  (String, Color?)? _certificate(L l) {
    final certs = nas.certificates;
    if (certs == null) return null;
    if (certs.isEmpty) return (l.notSetUp, null);
    final cert = certs.where((c) => c.isDefault).firstOrNull ?? certs.first;
    if (cert.broken) return (l.certBroken, Pal.bad);
    final till = cert.validTill;
    if (till == null) return null;
    final left = till.difference(DateTime.now());
    if (left.isNegative) return (l.certExpired, Pal.bad);
    return (l.certValidTill(formatDate(till.toLocal())), left.inDays < 30 ? Pal.warn : null);
  }

  (String, Color?)? _ddns(L l) => switch (nas.ddns) {
    null => null,
    [] => (l.notSetUp, null),
    final records when records.every((r) => r.ok) => (l.ddnsOk, Pal.ok),
    _ => (l.ddnsFailed, Pal.bad),
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final device = nas.device;
    final rows = <(String, (String, Color?)?)>[
      (
        l.dsmUpdate,
        _value(
          l,
          Part.update,
          () => switch (nas.updateAvailable) {
            true => (l.updateAvailable, Pal.warn),
            false => (l.updateNone, null),
            null => null,
          },
        ),
      ),
      (
        l.securityAdvisor,
        _value(
          l,
          Part.security,
          () => switch (nas.security) {
            null => null,
            final s when s.safe => (l.scanSafe, Pal.ok),
            final s when s.status == 'outOfDate' => (l.scanOutOfDate, Pal.warn),
            _ => (l.scanRisk, Pal.bad),
          },
        ),
      ),
      (l.certificate, _value(l, Part.certificates, () => _certificate(l))),
      ('DDNS', _value(l, Part.ddns, () => _ddns(l))),
      (
        'QuickConnect',
        _value(
          l,
          Part.quickConnect,
          () => switch (nas.quickConnect) {
            true => (l.switchedOn, null),
            false => (l.switchedOff, null),
            null => null,
          },
        ),
      ),
      (
        l.packageUpdates,
        _value(
          l,
          Part.packageUpdates,
          () => switch (nas.packageUpdates) {
            0 => (l.updateNone, null),
            final n? => (l.packageUpdatesAvailable(n), Pal.warn),
            null => null,
          },
        ),
      ),
      (l.shares, _value(l, Part.shares, () => nas.shares == null ? null : ('${nas.shares}', null))),
      (l.fan, nas.fanMode == null ? null : (fanText(l, nas.fanMode!), null)),
      (l.ups, nas.ups == null ? null : (upsText(l, nas.ups!), null)),
      (l.uptime, device == null ? null : (l.uptimeValue(device.uptime ~/ 86400, device.uptime % 86400 ~/ 3600), null)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(l.securityTitle),
        const SizedBox(height: 10),
        Panel(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Column(
                  children: [
                    for (final (name, value) in rows)
                      if (value case (final text, final color))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 150,
                                child: Text(name, style: const TextStyle(fontSize: 13, color: Pal.muted)),
                              ),
                              Expanded(
                                child: Text(
                                  text,
                                  textAlign: TextAlign.right,
                                  style: TextStyle(fontFamily: mono, fontSize: 13, color: color ?? Pal.text),
                                ),
                              ),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
              PanelRow(
                title: Text(l.packages),
                onTap: () => openPackages(context, nas),
                trailing: Summary(packagesSummary(l, nas)),
              ),
              PanelRow(
                title: Text(l.system),
                onTap: () => openPage(context, SystemPage(nas: nas)),
                trailing: const Summary(null),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Wer gerade über DSM, SMB und andere Dienste angemeldet ist
class ConnectionsCard extends StatelessWidget {
  const ConnectionsCard({super.key, required this.nas});

  final Nas nas;

  static const _count = 6;

  /// „2026/12/24 17:49:05“ → „24.12. 17:49“
  static String _short(String raw) => switch (RegExp(r'^\d{4}/(\d{2})/(\d{2}) (\d{2}:\d{2})').firstMatch(raw)) {
    final m? => '${m[2]}.${m[1]}. ${m[3]}',
    null => raw,
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(l.connections, trailing: nas.connections == null ? null : '${nas.connections!.length}'),
        const SizedBox(height: 10),
        sectionOr(
          nas.errors[Part.connections],
          nas.connections,
          (list) => list.isEmpty
              ? EmptyState(icon: Icons.inbox_outlined, title: l.noEntries)
              : Panel(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final (i, c) in list.take(_count).indexed)
                        PanelRow(
                          first: i == 0,
                          leading: const Led(Pal.ok),
                          title: Text(c.who),
                          detail: c.kind,
                          trailing: Text(
                            l.connectedSince(_short(c.since)),
                            style: const TextStyle(fontFamily: mono, fontSize: 12, color: Pal.muted),
                          ),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
