import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/models.dart';
import '../data/nas.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme.dart';
import '../widgets/common.dart';
import '../widgets/device_view.dart';
import '../widgets/smart_panel.dart';
import '../widgets/volume_panel.dart';
import 'detail_page.dart';

Widget _state(L l, bool healthy) =>
    StateText(healthy ? l.healthy : l.problem, on: true, color: healthy ? Pal.ok : Pal.bad);

/// „Speicherpool 1“ zur Kennung eines Pools
String? _poolName(L l, Storage storage, String id) => switch (storage.pools.where((p) => p.id == id).firstOrNull) {
  final p? => l.pool(p.number),
  null => null,
};

/// Hersteller, Größe und Anschluss in einer Zeile
String _summary(L l, Disk disk) =>
    [disk.vendor, formatBytes(disk.size, l.localeName, digits: 1), disk.type].where((t) => t.isNotEmpty).join(' · ');

/// Bereich „Speicher“: alle Laufwerke als Liste, dann Volumes, Speicherpools und SSD-Caches.
/// Ein Laufwerk öffnet seine eigene Seite.
class StoragePage extends StatelessWidget {
  const StoragePage({super.key, required this.nas, this.selected, this.onSelect});

  final Nas nas;

  /// Breit: das Laufwerk rechts neben der Liste (ohne Auswahl das erste) und wie man es wechselt
  final String? selected;
  final void Function(Disk disk)? onSelect;

  Widget _drives(BuildContext context, List<Disk> disks, {String? chosen}) {
    final l = L.of(context);
    return Panel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, d) in disks.indexed)
            PanelRow(
              first: i == 0,
              selected: d.id == chosen,
              leading: Led(d.healthy ? Pal.ok : Pal.bad, square: !d.healthy),
              title: Text(diskName(l, d)),
              detail: [
                _summary(l, d),
                if (d.remainLife != null) '${l.remainLife}\u00a0${d.remainLife}\u00a0%',
              ].join(' · '),
              onTap: chosen == null ? () => openDrive(context, nas, d) : () => onSelect?.call(d),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${d.temp}°',
                    style: const TextStyle(fontFamily: mono, fontSize: 13, color: Pal.muted),
                  ),
                  // Breit steht das Laufwerk daneben: kein Pfeil, der eine neue Seite verspricht
                  if (chosen == null) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right, size: 20, color: Pal.muted),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Laufwerke und Steckkarten als Listen
  List<Widget> _lists(BuildContext context, Storage storage, {String? chosen}) {
    final l = L.of(context);
    final disks = storage.disks;
    return [
      SectionLabel(l.drives, trailing: l.drivesHealthy(disks.where((d) => d.healthy).length, disks.length)),
      const SizedBox(height: 10),
      if (storage.bayDisks.isEmpty)
        EmptyState(icon: Icons.storage_outlined, title: l.noDrives)
      else
        _drives(context, storage.bayDisks, chosen: chosen),
      if (storage.m2Disks.isNotEmpty) ...[
        const SizedBox(height: 12),
        SectionLabel(l.m2),
        const SizedBox(height: 10),
        _drives(context, storage.m2Disks, chosen: chosen),
      ],
    ];
  }

  Widget _wide(BuildContext context) => PageList(
    onRefresh: nas.refresh,
    maxWidth: double.infinity,
    children: [
      sectionOr(nas.errors[Part.storage], nas.storage, (storage) {
        final l = L.of(context);
        final disk = storage.disks.where((d) => d.id == selected).firstOrNull ?? storage.disks.firstOrNull;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 380,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _lists(context, storage, chosen: disk?.id ?? ''),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (disk == null)
                    EmptyState(icon: Icons.storage_outlined, title: l.noDrives)
                  else ...[
                    _DriveHead(storage: storage, disk: disk),
                    const SizedBox(height: 12),
                    _driveFacts(l, storage, disk, nas.utilization?.disks[disk.id]),
                    if (disk.smartSupported) ...[
                      const SizedBox(height: 12),
                      SmartPanel(key: ValueKey(disk.id), repo: nas.repo, disk: disk),
                    ],
                  ],
                  ..._spaces(l, storage),
                ],
              ),
            ),
          ],
        );
      }),
    ],
  );

  @override
  Widget build(BuildContext context) {
    if (isWide(context)) return _wide(context);
    final l = L.of(context);
    return PageList(
      onRefresh: nas.refresh,
      children: [
        sectionOr(nas.errors[Part.storage], nas.storage, (storage) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [..._lists(context, storage), ..._spaces(l, storage)],
          );
        }),
      ],
    );
  }

  /// Volumes, Speicherpools und SSD-Caches
  List<Widget> _spaces(L l, Storage storage) {
    final locale = l.localeName;
    return [
      for (final v in storage.volumes)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: VolumePanel(
            v,
            facts: [
              (l.fileSystem, v.fs),
              (l.raid, v.raid),
              (l.path, v.path),
              (l.onPool, _poolName(l, storage, v.pool)),
              (l.volumeEncrypted, v.encrypted ? l.yes : l.no),
            ],
          ),
        ),
      for (final p in storage.pools)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: FactsPanel(
            title: l.pool(p.number),
            trailing: _state(l, p.healthy),
            facts: [
              (l.raid, p.raid),
              (l.state, stateText(l, p.status)),
              (l.drives, l.drivesIntact(p.healthyDisks, p.disks)),
              (l.capacity, formatBytes(p.total, locale)),
              (l.lastScrub, p.lastScrub == null ? null : formatTime(p.lastScrub!)),
            ],
          ),
        ),
      for (final c in storage.caches)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: FactsPanel(
            title: l.cache,
            trailing: _state(l, c.healthy),
            facts: [
              (
                l.forVolume,
                switch (storage.volumes.where((v) => v.id == c.volume).firstOrNull) {
                  final v? => l.volume(v.number),
                  null => null,
                },
              ),
              (
                l.mode,
                switch (c.mode) {
                  'write' => l.cacheReadWrite,
                  'read' => l.cacheReadOnly,
                  final other => other,
                },
              ),
              (l.raid, c.raid),
              (l.state, stateText(l, c.status)),
              (l.capacity, formatBytes(c.total, locale)),
              (l.used, formatBytes(c.occupied, locale)),
              (l.hitRate, c.hitRate == null ? null : '${c.hitRate} %'),
              (l.hitRateWrite, c.hitRateWrite == null ? null : '${c.hitRateWrite} %'),
            ],
          ),
        ),
    ];
  }
}

/// Öffnet ein Laufwerk als eigene Seite: Zustand, Temperatur, seine Lage im Gerät und alle Angaben
void openDrive(BuildContext context, Nas nas, Disk disk) {
  final id = disk.id;
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => DetailPage(
        nas: nas,
        title: diskName(L.of(context), disk),
        children: (context) {
          final l = L.of(context);
          final storage = nas.storage;
          final d = storage?.disks.where((d) => d.id == id).firstOrNull;
          if (storage == null || d == null) return [EmptyState(icon: Icons.storage_outlined, title: l.noDrives)];
          return [
            _DriveHead(storage: storage, disk: d),
            _driveFacts(l, storage, d, nas.utilization?.disks[d.id]),
            if (d.smartSupported) SmartPanel(key: ValueKey(d.id), repo: nas.repo, disk: d),
          ];
        },
      ),
    ),
  );
}

Widget _driveFacts(L l, Storage storage, Disk disk, DiskLoad? load) {
  final locale = l.localeName;
  return FactsPanel(
    title: disk.model.isEmpty ? diskName(l, disk) : disk.model,
    facts: [
      (l.firmware, disk.firmware),
      (l.location, disk.location),
      (l.serial, disk.serial),
      // Wozu das Laufwerk gehört, in Worten
      (l.usage, _poolName(l, storage, disk.usedBy) ?? (disk.usedBy.contains('cache') ? l.cache : disk.usedBy)),
      (l.state, stateText(l, disk.status)),
      (l.smartState, stateText(l, disk.smartStatus)),
      (l.remainLife, disk.remainLife == null ? null : '${disk.remainLife} %'),
      (l.unc, disk.unc?.toString()),
      if (load != null) ...[
        (l.activity, '${load.utilization} %'),
        (l.read, formatRate(load.read, locale)),
        (l.write, formatRate(load.write, locale)),
      ],
      // Kann es den Test, steht er darunter in einer eigenen Karte
      if (!disk.smartSupported) (l.smartTest, l.notPossible),
    ],
  );
}

/// Kopf der Laufwerksseite: Zustand, Temperatur, das Wichtigste in einer Zeile und rechts die Lage im Gerät
class _DriveHead extends StatelessWidget {
  const _DriveHead({required this.storage, required this.disk});

  final Storage storage;
  final Disk disk;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    // Die Lage ist nur eindeutig, wenn das Laufwerk vorn steckt und seine Nummer kein zweites trägt
    final inFront = !disk.m2 && storage.bayDisks.where((d) => d.slot == disk.slot).length == 1;
    return Panel(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _state(l, disk.healthy),
                const SizedBox(height: 6),
                Text('${disk.temp} °C', style: const TextStyle(fontFamily: mono, fontSize: 30, height: 1.15)),
                const SizedBox(height: 6),
                Text(_summary(l, disk), style: const TextStyle(fontSize: 13, color: Pal.muted)),
              ],
            ),
          ),
          if (inFront) ...[const SizedBox(width: 16), _Position(storage: storage, disk: disk)],
        ],
      ),
    );
  }
}

/// Kleines Abbild der Front, gezählt wie das Gerätebild: zeigt, in welchem Schacht das Laufwerk steckt
class _Position extends StatelessWidget {
  const _Position({required this.storage, required this.disk});

  final Storage storage;
  final Disk disk;

  @override
  Widget build(BuildContext context) {
    final taken = {for (final d in storage.bayDisks) d.slot};
    Widget cell(int slot) => Expanded(
      child: Container(
        height: 9,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(2),
          color: slot > storage.bays
              ? null
              : slot == disk.slot
              ? (disk.healthy ? Pal.ok : Pal.bad)
              : (taken.contains(slot) ? Pal.frame : Pal.shell),
        ),
      ),
    );
    return Semantics(
      label: L.of(context).bayPosition(disk.slot),
      child: Container(
        width: 84,
        padding: const EdgeInsets.fromLTRB(6, 9, 6, 6),
        decoration: BoxDecoration(
          color: Pal.ground,
          border: Border.all(color: Pal.frame, width: 2),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(8), bottom: Radius.circular(4)),
        ),
        child: Column(
          children: [
            for (var slot = 1; slot <= storage.bays; slot += 2)
              Padding(
                padding: EdgeInsets.only(top: slot == 1 ? 0 : 3),
                child: Row(children: [cell(slot), const SizedBox(width: 4), cell(slot + 1)]),
              ),
          ],
        ),
      ),
    );
  }
}
