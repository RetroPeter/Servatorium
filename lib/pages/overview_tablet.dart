import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/models.dart';
import '../data/nas.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme.dart';
import '../widgets/common.dart';
import '../widgets/device_view.dart';
import '../widgets/sparkline.dart';
import '../widgets/volume_panel.dart';
import 'entries_page.dart';
import 'overview_cards.dart';
import 'overview_parts.dart';

/// Startseite auf dem Tablet. Quer: Kennzahlen mit Verlauf oben, darunter drei Spalten.
/// Hoch: Gerätefront neben Belegung und Verlauf, darunter zwei Spalten.
class TabletOverview extends StatelessWidget {
  const TabletOverview({super.key, required this.nas, required this.onDisk, required this.onContainers});

  final Nas nas;
  final void Function(Disk disk) onDisk;
  final VoidCallback onContainers;

  static const _frontWidth = 372.0;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final device = sectionOr(
      nas.errors[Part.storage],
      nas.storage,
      (storage) => DeviceView(
        storage: storage,
        device: nas.device,
        utilization: nas.utilization,
        links: nas.links,
        onDisk: onDisk,
      ),
    );
    final notes = _stack([MessagesCard(nas: nas), SecurityCard(nas: nas)]);
    final services = _stack([
      EntryList(
        title: l.containers,
        summary: containersSummary(l, nas),
        error: nas.errors[Part.containers],
        entries: containerEntries(nas),
        onTap: onContainers,
        states: (l.stateRunning, l.stateStopped),
        footer: switch (nas.projects) {
          final p? when p.isNotEmpty =>
            '${l.projects}: ${l.projectsSummary(p.where((x) => x.running).length, p.where((x) => !x.running).length)}',
          _ => null,
        },
      ),
      EntryList(
        title: l.tasks,
        summary: entriesSummary(l, nas.tasks?.map((t) => t.enabled)),
        error: nas.errors[Part.tasks],
        entries: taskEntries(l, nas),
      ),
      EntryList(
        title: l.users,
        summary: entriesSummary(l, nas.users?.map((u) => u.active)),
        error: nas.errors[Part.users],
        entries: userEntries(nas),
      ),
      PowerButtons(nas: nas),
    ]);
    final rows = isLandscape(context)
        ? [
            _Band(nas: nas),
            _side([
              SizedBox(
                width: _frontWidth,
                child: _stack([device, ConnectionsCard(nas: nas)]),
              ),
              Expanded(child: notes),
              Expanded(child: services),
            ]),
          ]
        : [
            _side([
              SizedBox(width: _frontWidth, child: device),
              Expanded(
                child: _stack([
                  for (final v in nas.storage?.volumes ?? const <Volume>[]) VolumePanel(v),
                  UsageTiles(nas: nas),
                  HistoryCard(nas: nas),
                ]),
              ),
            ]),
            _side([
              Expanded(child: _stack([notes, ConnectionsCard(nas: nas)])),
              Expanded(child: services),
            ]),
          ];
    return PageList(onRefresh: nas.refresh, maxWidth: double.infinity, children: rows);
  }
}

Widget _stack(List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    for (final (i, c) in children.indexed) ...[if (i > 0) const SizedBox(height: 12), c],
  ],
);

Widget _side(List<Widget> children) => Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    for (final (i, c) in children.indexed) ...[if (i > 0) const SizedBox(width: 16), c],
  ],
);

/// Was am Speicher nicht stimmt, für die Kopfzeile und die Kachel „Zustand“
String? problemSubject(L l, Storage s) {
  if (s.disks.where((d) => !d.healthy).firstOrNull case final d?) return diskName(l, d);
  if (s.volumes.where((v) => !v.healthy).firstOrNull case final v?) return l.volume(v.number);
  if (s.pools.where((p) => !p.healthy).firstOrNull case final p?) return l.pool(p.number);
  return s.caches.any((c) => !c.healthy) ? l.cache : null;
}

/// Quer: Zustand, Belegung, CPU, RAM, Netzwerk und Temperatur nebeneinander
class _Band extends StatelessWidget {
  const _Band({required this.nas});

  final Nas nas;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final locale = l.localeName;
    final storage = nas.storage;
    final u = nas.utilization;
    final volume = switch (storage?.volumes) {
      final v? when v.isNotEmpty => v.reduce((a, b) => a.percent >= b.percent ? a : b),
      _ => null,
    };
    List<double> trace(num Function(Utilization u) pick) => [for (final h in nas.history) pick(h).toDouble()];
    final tiles = [
      _Kpi(
        l.stateTile,
        storage == null ? '–' : (storage.healthy ? l.allGood : l.problem),
        color: storage == null ? Pal.text : (storage.healthy ? Pal.ok : Pal.bad),
        sub: storage == null ? null : problemSubject(l, storage),
      ),
      if (volume != null)
        _Kpi(
          l.volume(volume.number),
          formatPercent(volume.percent, locale),
          color: !volume.healthy ? Pal.bad : (volume.nearlyFull ? Pal.warn : Pal.text),
          sub: l.freeOf(formatBytes(volume.free, locale), formatBytes(volume.total, locale)),
        ),
      _Kpi(l.cpu, u == null ? '–' : '${u.cpu} %', trace: trace((h) => h.cpu), floor: 10),
      _Kpi(l.ram, u == null ? '–' : '${u.memory} %', trace: trace((h) => h.memory), floor: 10),
      _Kpi(
        l.networkDown,
        u == null ? '–' : formatRate(u.rx, locale),
        trace: trace((h) => h.rx),
        traceColor: Pal.down,
        floor: 1024,
      ),
      _Kpi(l.temperature, switch (nas.device?.temperature) {
        final t? => '$t °C',
        null => '–',
      }),
    ];
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, t) in tiles.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(flex: i == 0 ? 13 : 10, child: t),
          ],
        ],
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi(
    this.label,
    this.value, {
    this.color = Pal.text,
    this.sub,
    this.trace,
    this.traceColor = Pal.text,
    this.floor = 1,
  });

  final String label;
  final String value;
  final Color color;
  final String? sub;
  final List<double>? trace;
  final Color traceColor;
  final double floor;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: Pal.muted),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(fontFamily: mono, fontSize: 19, fontWeight: FontWeight.w500, color: color),
          ),
        ),
        if (sub != null) ...[
          const SizedBox(height: 2),
          Text(
            sub!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Pal.muted),
          ),
        ],
        if (trace != null) ...[
          const Spacer(),
          const SizedBox(height: 6),
          Sparkline(trace!, color: traceColor, floor: floor),
        ],
      ],
    ),
  );
}
