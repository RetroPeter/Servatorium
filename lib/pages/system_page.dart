import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/models.dart';
import '../data/nas.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';
import 'detail_page.dart';

/// Lüftermodus in Worten
String fanText(L l, String mode) => switch (mode) {
  'coolfan' => l.fanCool,
  'quietfan' => l.fanQuiet,
  'fullfan' => l.fanFull,
  _ => mode,
};

/// USV in einer Zeile: aus, nicht verbunden oder Modell, Zustand und Ladung
String upsText(L l, Ups u) {
  if (!u.enabled) return l.upsOff;
  if (!u.connected) return l.upsDisconnected;
  return [u.model, u.status, if (u.charge > 0) '${u.charge} %'].where((t) => t.isNotEmpty).join(' · ');
}

/// Alles, was die NAS über sich meldet: Gerät, Prozessor, Arbeitsspeicher, Netzwerk und Betrieb.
class SystemPage extends StatelessWidget {
  const SystemPage({super.key, required this.nas});

  final Nas nas;

  /// Wert im Abschnitt „Betrieb“, wo jede Zeile aus einem eigenen Abruf kommt. Scheitert der, steht
  /// sein Fehler an derselben Stelle; solange er lädt, stehen dort drei Punkte.
  String? _from<T extends Object>(BuildContext context, Part part, T? loaded, String? Function(T) text) {
    final error = nas.errors[part];
    if (error != null) return errorText(context, error);
    return loaded == null ? '…' : text(loaded);
  }

  List<Widget> _panels(BuildContext context) {
    final l = L.of(context);
    final locale = l.localeName;
    // Ausstattung aus einem eigenen Abruf: Fehlt sie, bleiben ihre Zeilen weg und der Grund steht darunter
    final sys = nas.system;
    return [
      sectionOr(
        nas.errors[Part.device],
        nas.device,
        (d) => FactsPanel(
          title: l.tabDevice,
          facts: [
            (l.model, d.model),
            (l.serial, d.serial),
            (l.dsmVersion, d.version),
            (l.firmwareDate, sys?.firmwareDate),
            (l.uptime, l.uptimeValue(d.uptime ~/ 86400, d.uptime % 86400 ~/ 3600)),
            // Die zweite Quelle schreibt die Uhrzeit lesbarer
            (l.systemTime, sys != null && sys.time.isNotEmpty ? sys.time : d.time),
            (l.timeZone, sys?.timeZone),
            (l.ntpServer, sys?.ntpServer),
            (l.temperature, d.temperature == null ? null : '${d.temperature} °C'),
            for (final card in sys?.cards ?? const <({String slot, String name})>[]) (l.cardSlot(card.slot), card.name),
            (l.usbDevices, sys?.usb.join('\n')),
          ],
        ),
      ),
      if (nas.errors[Part.system] case final error?) SectionError(error),
      sectionOr(
        nas.errors[Part.utilization],
        nas.utilization,
        (u) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FactsPanel(
              title: l.processor,
              facts: [
                (l.cpuType, sys?.cpu),
                (l.cores, sys == null || sys.cores == 0 ? null : '${sys.cores}'),
                (l.clock, sys == null || sys.clock == 0 ? null : '${formatNumber(sys.clock / 1000, locale)} GHz'),
                (l.activity, '${u.cpu} %'),
                (l.cpuUser, '${u.cpuUser} %'),
                (l.cpuSystem, '${u.cpuSystem} %'),
                (l.cpuOther, '${u.cpuOther} %'),
                (l.loadAverage, u.load.map((v) => formatNumber(v, locale)).join(' · ')),
              ],
            ),
            const SizedBox(height: 12),
            FactsPanel(
              title: l.memory,
              facts: [
                (l.installed, u.memorySize == 0 ? null : formatBytes(u.memorySize, locale, digits: 0)),
                (l.used, '${u.memory} %'),
                (l.memoryFree, formatBytes(u.memoryFree, locale)),
                (l.memoryCached, formatBytes(u.memoryCached, locale)),
                (l.swap, '${u.swap} %'),
              ],
            ),
            const SizedBox(height: 12),
            FactsPanel(
              title: l.network,
              facts: [
                for (final p in u.ports) (p.label, '↑ ${formatRate(p.tx, locale)}  ↓ ${formatRate(p.rx, locale)}'),
              ],
            ),
          ],
        ),
      ),
      FactsPanel(
        title: l.operation,
        facts: [
          (l.systemState, _from(context, Part.status, nas.status, (s) => s.crashed ? l.crashed : l.allGood)),
          (l.updateReady, _from(context, Part.status, nas.status, (s) => s.upgradeReady ? l.yes : l.no)),
          (l.fan, _from(context, Part.fan, nas.fanMode, (mode) => fanText(l, mode))),
          (l.ups, _from(context, Part.ups, nas.ups, (u) => upsText(l, u))),
          (l.externalDrives, _from(context, Part.external, nas.external, (e) => l.externalCount(e.usb, e.esata))),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) => DetailPage(nas: nas, title: L.of(context).system, children: _panels);
}
