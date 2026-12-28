import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/models.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Name, wie ihn die NAS nennt („Laufwerk 3“, „Cache-Gerät 1-2“)
String diskName(L l, Disk disk) => disk.name.isEmpty ? l.drive(disk.slot) : disk.name;

/// Das Gerätebild: die Front einer DiskStation. Oben ihre Leuchten, darunter die liegenden Träger in
/// zwei Spalten, gezählt wie am Gerät (links 1, 3, 5 …, rechts 2, 4, 6 …), und was innen steckt.
/// Ein Laufwerk mit Problem leuchtet an seinem Platz rot.
class DeviceView extends StatelessWidget {
  const DeviceView({super.key, required this.storage, this.device, this.utilization, this.links, required this.onDisk});

  final Storage storage;
  final DeviceInfo? device;
  final Utilization? utilization;
  final List<Link>? links;
  final void Function(Disk disk) onDisk;

  static const _small = TextStyle(fontSize: 11, color: Pal.muted);

  Widget _tray(Disk d, {bool stick = false}) => _Tray(d.slot, disk: d, stick: stick, onTap: () => onDisk(d));

  /// Ein Träger je Schacht, leere eingeschlossen. Teilen sich zwei Laufwerke eine Nummer (das kann
  /// mit einer Erweiterungseinheit vorkommen), stehen stattdessen alle Laufwerke der Reihe nach.
  List<Widget> _trays() {
    final bySlot = {for (final d in storage.bayDisks) d.slot: d};
    if (bySlot.length != storage.bayDisks.length) return storage.bayDisks.map(_tray).toList();
    return [
      for (var slot = 1; slot <= storage.bays; slot++)
        switch (bySlot[slot]) {
          final d? => _tray(d),
          null => _Tray(slot),
        },
    ];
  }

  Widget _blend({required bool top, required List<Widget> children}) {
    const line = BorderSide(color: Pal.line);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Pal.strip,
        border: top ? const Border(bottom: line) : const Border(top: line),
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: children),
    );
  }

  Widget _front(L l) {
    final trays = _trays();
    final warm = device?.temperatureWarn ?? false;
    // Leuchten hat die Front nur für die eingebauten Anschlüsse
    final lan = links?.where((k) => k.number != null).toList() ?? const <Link>[];
    return Container(
      clipBehavior: Clip.antiAlias,
      // Der Rahmen liegt davor, damit die Blenden bis in die runden Ecken reichen
      foregroundDecoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18), bottom: Radius.circular(8)),
        border: Border.all(color: Pal.frame, width: 2),
      ),
      decoration: const BoxDecoration(
        color: Pal.ground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(18), bottom: Radius.circular(8)),
      ),
      padding: const EdgeInsets.all(2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _blend(
            top: true,
            children: [
              _Lamp(
                l.status,
                state: storage.healthy ? l.allGood : l.problem,
                color: storage.healthy ? Pal.ok : Pal.bad,
                square: !storage.healthy,
                ink: Pal.text,
              ),
              _Lamp(l.alarm, state: warm ? l.tempWarning : l.alarmOff, color: warm ? Pal.warn : Pal.line, square: warm),
              // Die App ist verbunden, also läuft das Gerät: reine Zierde
              const ExcludeSemantics(child: _Power()),
              if (lan.isNotEmpty)
                Row(
                  children: [
                    const Text('LAN', style: _small),
                    for (final k in lan) Padding(padding: const EdgeInsets.only(left: 4), child: _LinkLamp(k)),
                  ],
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                for (var i = 0; i < trays.length; i += 2)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 6),
                    child: Row(
                      children: [
                        Expanded(child: trays[i]),
                        const SizedBox(width: 10),
                        Expanded(child: i + 1 < trays.length ? trays[i + 1] : const SizedBox()),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          _blend(
            top: false,
            children: [
              Text(device == null ? l.running : l.runningSince(device!.uptime ~/ 86400), style: _small),
              if (device != null) Text(device!.model, style: _small.copyWith(fontFamily: mono)),
            ],
          ),
        ],
      ),
    );
  }

  /// Was man von vorn nicht sieht: die Steckkarten und der Datenverkehr
  Widget _inside(L l) {
    final locale = l.localeName;
    final u = utilization;
    final connected = [
      for (final k in links ?? const <Link>[])
        if (k.connected) k.speed > 0 ? '${k.label} · ${k.speed} Mbit/s' : k.label,
    ];
    const small = TextStyle(fontSize: 12, color: Pal.muted);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Pal.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Pal.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (storage.m2Disks.isNotEmpty) ...[
            Text(l.m2, style: small),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [for (final d in storage.m2Disks) SizedBox(width: 112, child: _tray(d, stick: true))],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: Pal.line),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: Text(
                  connected.isEmpty ? l.network : connected.join(', '),
                  style: small,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (u != null)
                Text.rich(
                  TextSpan(
                    style: const TextStyle(fontFamily: mono, fontSize: 12),
                    children: [
                      TextSpan(
                        text: '↑ ${formatRate(u.tx, locale)}',
                        style: const TextStyle(color: Pal.up),
                      ),
                      const TextSpan(text: '  '),
                      TextSpan(
                        text: '↓ ${formatRate(u.rx, locale)}',
                        style: const TextStyle(color: Pal.down),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    const foot = SizedBox(
      width: 46,
      height: 6,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Pal.frame,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(4)),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _front(l),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 26),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [foot, foot]),
        ),
        const SizedBox(height: 12),
        _inside(l),
      ],
    );
  }
}

/// Eine beschriftete Leuchte der Gerätefront
class _Lamp extends StatelessWidget {
  const _Lamp(this.name, {required this.state, required this.color, this.square = false, this.ink = Pal.muted});

  final String name;

  /// Was die Leuchte gerade bedeutet, zum Vorlesen
  final String state;
  final Color color;
  final bool square;
  final Color ink;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$name: $state',
    excludeSemantics: true,
    child: Row(
      children: [
        Led(color, square: square),
        const SizedBox(width: 6),
        Text(name, style: TextStyle(fontSize: 11, color: ink)),
      ],
    ),
  );
}

class _Power extends StatelessWidget {
  const _Power();

  @override
  Widget build(BuildContext context) => Container(
    width: 34,
    height: 22,
    decoration: BoxDecoration(
      color: Pal.ground,
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: Pal.frame),
    ),
    child: const Icon(Icons.power_settings_new, size: 14, color: Pal.down),
  );
}

/// Leuchte eines eingebauten Anschlusses: grün, wenn ein Kabel mit Verbindung steckt
class _LinkLamp extends StatelessWidget {
  const _LinkLamp(this.link);

  final Link link;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Semantics(
      label: '${link.label}, ${link.connected ? l.linkOn : l.linkOff}',
      excludeSemantics: true,
      child: Container(
        width: 16,
        height: 16,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: link.connected ? Pal.ok : Pal.frame),
        ),
        child: Text(
          '${link.number}',
          style: TextStyle(fontFamily: mono, fontSize: 10, height: 1, color: link.connected ? Pal.ok : Pal.muted),
        ),
      ),
    );
  }
}

/// Ein Laufwerksträger, ohne [disk] ein leerer Schacht. Als [stick] ist es eine Steckkarte im Gerät:
/// links die Kontakte statt rechts der Griff mit Schloss.
class _Tray extends StatelessWidget {
  const _Tray(this.slot, {this.disk, this.stick = false, this.onTap});

  final int slot;
  final Disk? disk;
  final bool stick;
  final VoidCallback? onTap;

  static const _height = 46.0;

  /// Streifen von 2 Punkten im Wechsel, wie die Kontakte einer Steckkarte
  static const _contacts = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment(0, -1 + 2 * 4 / _height),
      tileMode: TileMode.repeated,
      colors: [Pal.lock, Pal.lock, Pal.strip, Pal.strip],
      stops: [0, 0.5, 0.5, 1],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final d = disk;
    final healthy = d?.healthy ?? true;
    final line = d == null ? Pal.line : (healthy ? Pal.frame : Pal.bad);
    return Semantics(
      button: d != null,
      label: d == null ? l.emptyBay(slot) : l.diskSemantics(diskName(l, d), d.temp, healthy ? l.healthy : l.problem),
      excludeSemantics: true,
      child: Material(
        color: d == null ? Pal.strip : Pal.tray,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: BorderSide(color: line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: _height,
            child: Row(
              children: [
                if (stick)
                  const SizedBox(
                    width: 7,
                    height: _height,
                    child: DecoratedBox(decoration: _contacts),
                  ),
                SizedBox(width: stick ? 8 : 10),
                Led(d == null ? Pal.line : (healthy ? Pal.ok : Pal.bad), square: !healthy),
                const SizedBox(width: 8),
                Text(
                  '$slot',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: d == null ? Pal.muted : Pal.text),
                ),
                const Spacer(),
                Text(
                  d == null ? l.empty : '${d.temp}°',
                  style: const TextStyle(fontFamily: mono, fontSize: 12, color: Pal.muted),
                ),
                const SizedBox(width: 8),
                if (!stick)
                  Container(
                    width: 34,
                    height: _height,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: d == null ? Pal.card : Pal.handle,
                      border: Border(left: BorderSide(color: line)),
                    ),
                    child: const _Lock(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Lock extends StatelessWidget {
  const _Lock();

  @override
  Widget build(BuildContext context) => Container(
    width: 14,
    height: 14,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Pal.ground,
      shape: BoxShape.circle,
      border: Border.all(color: Pal.lock),
    ),
    child: const SizedBox(
      width: 4,
      height: 4,
      child: DecoratedBox(
        decoration: BoxDecoration(color: Pal.lock, shape: BoxShape.circle),
      ),
    ),
  );
}
