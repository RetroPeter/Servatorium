import 'package:material_ui/material_ui.dart';

import '../core/models.dart';
import '../core/scope.dart';
import '../data/nas.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme.dart';
import '../widgets/common.dart';
import 'entries_page.dart';

/// Bausteine der Startseite, die Telefon und Tablet gemeinsam nutzen

void openPage(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

List<Entry>? taskEntries(L l, Nas nas) => nas.tasks
    ?.map(
      (t) => (
        name: t.name,
        on: t.enabled,
        detail: [
          if (t.next.isNotEmpty) l.nextRun(t.next == 'bootup' ? l.atBoot : t.next),
          if (t.owner.isNotEmpty) t.owner,
          if (t.action.isNotEmpty) t.action,
        ].join(' · '),
      ),
    )
    .toList();

List<Entry>? userEntries(Nas nas) =>
    nas.users?.map((u) => (name: u.name, detail: u.description, on: u.active)).toList();

List<Entry>? containerEntries(Nas nas) =>
    nas.containers?.map((c) => (name: c.name, detail: c.upStatus, on: c.running)).toList();

/// Pakete nach Namen, mit Version und angebotenem Update
List<Entry>? packageEntries(L l, Nas nas) {
  final installed = nas.packages;
  if (installed == null) return null;
  final offered = nas.offeredPackages ?? const <String, String>{};
  return [
    for (final p in [...installed]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())))
      (
        name: p.name,
        on: p.running,
        detail: [
          p.version,
          if (offered[p.id] case final v? when Package.build(v) > Package.build(p.version)) l.packageUpdateTo(v),
        ].join(' · '),
      ),
  ];
}

String packagesState(L l, List<Entry> list) =>
    l.packagesState(list.where((e) => e.on).length, list.where((e) => !e.on).length);

/// Rechts in der Zeile „Pakete“: angebotene Updates, sonst wie viele laufen
String? packagesSummary(L l, Nas nas) => switch ((nas.packageUpdates, packageEntries(l, nas))) {
  (final n?, _) when n > 0 => l.packageUpdatesShort(n),
  (_, final list?) => packagesState(l, list),
  _ => null,
};

void openPackages(BuildContext context, Nas nas) {
  final l = L.of(context);
  openPage(
    context,
    EntriesPage(
      nas: nas,
      part: Part.packages,
      entries: () => packageEntries(l, nas),
      title: l.packages,
      note: l.packagesNote,
      states: (l.stateRunning, l.stateStopped),
      summary: (list) => packagesState(l, list),
    ),
  );
}

String? containersSummary(L l, Nas nas) => switch (nas.containers) {
  final list? => l.containersRunning(list.where((c) => c.running).length),
  null => null,
};

/// Liste mit Überschrift: die Einträge selbst statt nur ihrer Zahl
class EntryList extends StatelessWidget {
  const EntryList({
    super.key,
    required this.title,
    required this.summary,
    required this.error,
    required this.entries,
    this.onTap,
    this.states,
    this.footer,
  });

  final String title;
  final String? summary;
  final Object? error;
  final List<Entry>? entries;
  final VoidCallback? onTap;

  /// Wörter für an und aus; ohne Angabe „Aktiv“ und „Deaktiviert“
  final (String, String)? states;

  /// Steht klein unter der letzten Zeile
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(title, trailing: summary),
        const SizedBox(height: 10),
        sectionOr(
          error,
          entries,
          (list) => list.isEmpty
              ? EmptyState(icon: Icons.inbox_outlined, title: l.noEntries)
              : Panel(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, e) in list.indexed)
                        PanelRow(
                          first: i == 0,
                          title: Text(e.name),
                          detail: e.detail,
                          onTap: onTap,
                          trailing: StateText(e.on ? (states?.$1 ?? l.active) : (states?.$2 ?? l.disabled), on: e.on),
                        ),
                      if (footer != null)
                        Container(
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                          decoration: const BoxDecoration(
                            border: Border(top: BorderSide(color: Pal.line)),
                          ),
                          child: Text(footer!, style: const TextStyle(fontSize: 12, color: Pal.muted)),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

/// CPU, RAM und Temperatur als Kacheln
class UsageTiles extends StatelessWidget {
  const UsageTiles({super.key, required this.nas});

  final Nas nas;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return sectionOr(
      nas.errors[Part.utilization],
      nas.utilization,
      (u) => Row(
        children: [
          Expanded(child: _Tile(l.cpu, '${u.cpu} %', meter: u.cpu / 100)),
          const SizedBox(width: 10),
          Expanded(child: _Tile(l.ram, '${u.memory} %', meter: u.memory / 100)),
          const SizedBox(width: 10),
          Expanded(
            child: _Tile(l.temperature, switch (nas.device?.temperature) {
              final t? => '$t °C',
              null => '–',
            }),
          ),
        ],
      ),
    );
  }
}

/// Kennzahl mit Namen, bei Anteilen mit Balken
class _Tile extends StatelessWidget {
  const _Tile(this.label, this.value, {this.meter});

  final String label;
  final String value;
  final double? meter;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Auf schmalen Geräten schrumpft der Name, statt umzubrechen
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(label, style: const TextStyle(fontSize: 12, color: Pal.muted)),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontFamily: mono, fontSize: 18, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        // Ohne Balken bleibt die Höhe gleich, damit die drei Kacheln bündig stehen
        meter == null ? const SizedBox(height: 4) : Meter(meter!),
      ],
    ),
  );
}

/// Neustart und Herunterfahren, jeweils erst nach Rückfrage
class PowerButtons extends StatelessWidget {
  const PowerButtons({super.key, required this.nas});

  final Nas nas;

  Future<void> _confirm(BuildContext context, {required bool restart}) async {
    final l = L.of(context);
    final session = context.session;
    final name = nas.server.name;
    final agreed = await confirmSheet(
      context,
      title: restart ? l.restartTitle(name) : l.shutdownTitle(name),
      text: restart ? l.restartText : l.shutdownText,
      yes: restart ? l.restartYes : l.shutdown,
      danger: !restart,
    );
    if (!agreed) return;
    try {
      await (restart ? nas.repo.reboot() : nas.repo.shutdown());
    } catch (e) {
      if (context.mounted) showError(context, e);
      return;
    }
    if (context.mounted) showMessage(context, restart ? l.restartSent : l.shutdownSent);
    await session.close();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Row(
      children: [
        for (final restart in [true, false]) ...[
          if (!restart) const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton(
              onPressed: () => _confirm(context, restart: restart),
              // Auf schmalen Geräten schrumpft das Wort, statt umzubrechen
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(restart ? l.restart : l.shutdown)),
            ),
          ),
        ],
      ],
    );
  }
}

/// Rechter Rand einer Zeile, die weiterführt
class Summary extends StatelessWidget {
  const Summary(this.text, {super.key});

  final String? text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (text != null) Text(text!, style: const TextStyle(fontSize: 13, color: Pal.muted)),
      const Icon(Icons.chevron_right, size: 20, color: Pal.muted),
    ],
  );
}
