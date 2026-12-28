import 'package:material_ui/material_ui.dart';

import '../data/nas.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme.dart';
import '../widgets/common.dart';
import 'detail_page.dart';

/// Eine Zeile der Listen „Aufgaben“, „Benutzer“ und „Pakete“
typedef Entry = ({String name, String detail, bool on});

/// „3 aktiv · 1 deaktiviert“, solange noch nichts geladen ist nichts
String? entriesSummary(L l, Iterable<bool>? active) {
  if (active == null) return null;
  final on = active.where((a) => a).length;
  return l.activeSummary(on, active.length - on);
}

/// Liste zum Ansehen: geplante Aufgaben, Benutzer oder Pakete
class EntriesPage extends StatelessWidget {
  const EntriesPage({
    super.key,
    required this.nas,
    required this.part,
    required this.entries,
    required this.title,
    required this.note,
    this.states,
    this.summary,
  });

  final Nas nas;
  final Part part;
  final List<Entry>? Function() entries;
  final String title;
  final String note;

  /// Wörter für an und aus und die Zusammenfassung; ohne Angabe „Aktiv“, „Deaktiviert“ und deren Zahl
  final (String, String)? states;
  final String? Function(List<Entry> list)? summary;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return DetailPage(
      nas: nas,
      title: title,
      children: (context) => [
        sectionOr(
          nas.errors[part],
          entries(),
          (list) => list.isEmpty
              ? EmptyState(icon: Icons.inbox_outlined, title: l.noEntries)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionLabel(title, trailing: summary?.call(list) ?? entriesSummary(l, list.map((e) => e.on))),
                    const SizedBox(height: 10),
                    Panel(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (final (i, e) in list.indexed)
                            PanelRow(
                              first: i == 0,
                              title: Text(e.name),
                              detail: e.detail,
                              trailing: StateText(
                                e.on ? (states?.$1 ?? l.active) : (states?.$2 ?? l.disabled),
                                on: e.on,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
        Text(note, style: const TextStyle(fontSize: 12, color: Pal.muted)),
      ],
    );
  }
}
