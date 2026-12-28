import 'package:material_ui/material_ui.dart';

import '../core/models.dart';
import '../data/nas.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme.dart';
import '../widgets/common.dart';

/// Bereich „Protokolle“: die neuesten Einträge, auf Wunsch nur Warnungen oder Fehler.
class LogsPage extends StatefulWidget {
  const LogsPage({super.key, required this.nas});

  final Nas nas;

  @override
  State<LogsPage> createState() => _LogsPageState();
}

class _LogsPageState extends State<LogsPage> {
  /// Nur diese Stufe zeigen; ohne Auswahl alle
  LogLevel? _level;

  static const _marks = {
    LogLevel.info: (Icons.circle_outlined, Pal.muted),
    LogLevel.warning: (Icons.warning_amber_outlined, Pal.warn),
    LogLevel.error: (Icons.error_outline, Pal.bad),
  };

  /// Breit: eine Zeile je Eintrag. Quer haben Art und Absender eigene Spalten, hochkant stehen sie
  /// klein unter der Meldung, damit sie nicht eng umbricht.
  Widget _table(L l, List<LogEntry> entries, {required bool columns}) {
    const muted = TextStyle(fontSize: 13, color: Pal.muted);
    const heading = TextStyle(fontSize: 11, letterSpacing: 0.8, fontWeight: FontWeight.w600, color: Pal.muted);
    final levels = {LogLevel.info: l.levelInfo, LogLevel.warning: l.levelWarning, LogLevel.error: l.levelError};
    Widget row(List<Widget> cells, {bool first = false, bool head = false}) => Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: head ? 10 : 9),
      decoration: BoxDecoration(
        border: first ? null : const Border(top: BorderSide(color: Pal.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 160, child: cells[0]),
          SizedBox(width: 110, child: cells[1]),
          if (columns) ...[SizedBox(width: 120, child: cells[2]), SizedBox(width: 110, child: cells[3])],
          Expanded(child: cells[4]),
        ],
      ),
    );
    return Panel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          row(
            [
              for (final t in [
                l.logTime,
                l.logLevel,
                l.logType,
                l.logWho,
                columns ? l.logText : '${l.logText} · ${l.logType} · ${l.logWho}',
              ])
                Text(t.toUpperCase(), style: heading),
            ],
            first: true,
            head: true,
          ),
          for (final e in entries)
            row([
              Text(e.time, style: muted.copyWith(fontFamily: mono, fontSize: 12)),
              Row(
                children: [
                  Icon(_marks[e.level]!.$1, size: 14, color: _marks[e.level]!.$2),
                  const SizedBox(width: 6),
                  Text(levels[e.level]!, style: TextStyle(fontSize: 13, color: _marks[e.level]!.$2)),
                ],
              ),
              Text(e.type, style: muted),
              Text(e.who, style: muted),
              columns
                  ? Text(e.text, style: const TextStyle(fontSize: 13))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.text, style: const TextStyle(fontSize: 13)),
                        if ([e.type, e.who].any((t) => t.isNotEmpty))
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              [e.type, e.who].where((t) => t.isNotEmpty).join(' · '),
                              style: muted.copyWith(fontSize: 12),
                            ),
                          ),
                      ],
                    ),
            ]),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final nas = widget.nas;
    final filters = {null: l.logsAll, LogLevel.warning: l.logsWarnings, LogLevel.error: l.logsErrors};
    final wide = isWide(context);
    return PageList(
      onRefresh: nas.refresh,
      maxWidth: wide ? double.infinity : 640,
      children: [
        SegmentedButton<LogLevel?>(
          showSelectedIcon: false,
          segments: [for (final f in filters.entries) ButtonSegment(value: f.key, label: Text(f.value))],
          selected: {_level},
          onSelectionChanged: (chosen) => setState(() => _level = chosen.first),
        ),
        sectionOr(nas.errors[Part.logs], nas.logs, (logs) {
          final shown = [
            for (final e in logs.entries)
              if (_level == null || e.level == _level) e,
          ];
          // Gefiltert wird nur, was geladen ist; ältere Einträge kennt die App nicht
          final scope = Text(
            l.logsScope(logs.entries.length, logs.total),
            style: const TextStyle(fontSize: 12, color: Pal.muted),
          );
          if (shown.isEmpty) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EmptyState(
                  icon: Icons.check_circle_outline,
                  title: _level == null ? l.noEntries : l.logsNone(filters[_level]!, logs.entries.length),
                ),
                const SizedBox(height: 12),
                scope,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              scope,
              const SizedBox(height: 10),
              if (wide)
                _table(l, shown, columns: isLandscape(context))
              else
                Panel(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final (i, e) in shown.indexed)
                        PanelRow(
                          first: i == 0,
                          title: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 2, right: 10),
                                child: Icon(_marks[e.level]!.$1, size: 16, color: _marks[e.level]!.$2),
                              ),
                              Expanded(
                                child: Text(e.text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w400)),
                              ),
                            ],
                          ),
                          detail: [e.time, e.who, e.type].where((t) => t.isNotEmpty).join(' · '),
                        ),
                    ],
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }
}
