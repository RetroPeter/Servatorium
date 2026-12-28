import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/format.dart';
import '../core/models.dart';
import '../data/nas.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme.dart';
import '../widgets/common.dart';
import 'detail_page.dart';

/// Bereich „Dienste“: Container ansehen, starten und stoppen.
class ContainersPage extends StatefulWidget {
  const ContainersPage({super.key, required this.nas});

  final Nas nas;

  @override
  State<ContainersPage> createState() => _ContainersPageState();
}

class _ContainersPageState extends State<ContainersPage> {
  /// Namen der Container, für die gerade ein Befehl läuft
  final _busy = <String>{};

  Future<void> _toggle(NasContainer c) async {
    final nas = widget.nas;
    setState(() => _busy.add(c.name));
    try {
      await nas.repo.setContainer(c.name, run: !c.running);
      await nas.loadContainers();
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy.remove(c.name));
    }
  }

  /// Alle Angaben zu einem Container
  static Widget _facts(L l, NasContainer c) => FactsPanel(
    title: c.name,
    trailing: StateText(c.running ? l.stateRunning : l.stateStopped, on: c.running),
    facts: [
      (l.image, c.image),
      (l.uptime, c.upStatus),
      (l.selfCheck, c.health),
      (l.started, c.started == null ? null : formatTime(c.started!)),
      (l.project, c.project),
      (l.address, c.address),
      (l.command, c.command),
    ],
  );

  /// Breit: der Container, der rechts im Einzelnen steht
  String? _chosen;

  Widget _toggleButton(L l, NasContainer c, {Size minimumSize = const Size(96, 40)}) => OutlinedButton(
    // Schmal genug für die Zeile, breit genug für beide Wörter
    style: OutlinedButton.styleFrom(minimumSize: minimumSize, padding: const EdgeInsets.symmetric(horizontal: 12)),
    onPressed: _busy.contains(c.name) ? null : () => _toggle(c),
    child: _busy.contains(c.name)
        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
        : Text(c.running ? l.stop : l.start),
  );

  /// Die Projekte des Container Managers, auf Telefon und Tablet gleich
  Widget _projects(L l) => sectionOr(widget.nas.errors[Part.projects], widget.nas.projects, (projects) {
    if (projects.isEmpty) return const SizedBox.shrink();
    final running = projects.where((p) => p.running).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(l.projects, trailing: l.projectsSummary(running, projects.length - running)),
        const SizedBox(height: 10),
        Panel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, p) in projects.indexed)
                PanelRow(
                  first: i == 0,
                  title: Text(p.name),
                  detail: p.running ? l.projectContainers(p.containers) : p.path,
                  trailing: StateText(p.running ? l.stateRunning : l.stateStopped, on: p.running),
                ),
            ],
          ),
        ),
      ],
    );
  });

  /// Breit: links Container und Projekte, rechts der gewählte Container mit Starten oder Stoppen
  Widget _wide(L l, List<NasContainer> containers) {
    final on = containers.where((c) => c.running).length;
    final chosen = containers.where((c) => c.name == _chosen).firstOrNull ?? containers.firstOrNull;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 380,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionLabel(l.containers, trailing: l.containersSummary(on, containers.length - on)),
              const SizedBox(height: 10),
              Panel(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final (i, c) in containers.indexed)
                      PanelRow(
                        first: i == 0,
                        selected: c == chosen,
                        title: Text(c.name, style: const TextStyle(fontFamily: mono, fontSize: 14)),
                        detail: c.image,
                        onTap: () => setState(() => _chosen = c.name),
                        trailing: StateText(c.running ? l.stateRunning : l.stateStopped, on: c.running),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _projects(l),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: chosen == null
              ? EmptyState(icon: Icons.widgets_outlined, title: l.noSelection)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _facts(l, chosen),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _toggleButton(l, chosen, minimumSize: const Size(160, 44)),
                    ),
                    const SizedBox(height: 12),
                    Text(l.containerNote, style: const TextStyle(fontSize: 12, color: Pal.muted)),
                  ],
                ),
        ),
      ],
    );
  }

  /// Alle Angaben zu einem Container, auf einer eigenen Seite
  void _show(String name) {
    final nas = widget.nas;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailPage(
          nas: nas,
          title: name,
          children: (context) {
            final l = L.of(context);
            final c = nas.containers?.where((c) => c.name == name).firstOrNull;
            if (c == null) return [EmptyState(icon: Icons.widgets_outlined, title: l.noEntries)];
            return [_facts(l, c)];
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final nas = widget.nas;
    final error = nas.errors[Part.containers];
    final wide = isWide(context);
    return PageList(
      onRefresh: nas.refresh,
      maxWidth: wide ? double.infinity : 640,
      children: [
        if (error case ApiException(code: 'not_supported'))
          EmptyState(icon: Icons.widgets_outlined, title: l.noContainerManager)
        else
          sectionOr(error, nas.containers, (containers) {
            if (containers.isEmpty) return EmptyState(icon: Icons.widgets_outlined, title: l.noEntries);
            if (wide) return _wide(l, containers);
            final on = containers.where((c) => c.running).length;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionLabel(l.containers, trailing: l.containersSummary(on, containers.length - on)),
                const SizedBox(height: 10),
                Panel(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final (i, c) in containers.indexed)
                        PanelRow(
                          first: i == 0,
                          title: Text(c.name, style: const TextStyle(fontFamily: mono, fontSize: 14)),
                          detail: [c.upStatus, c.image].where((t) => t.isNotEmpty).join('\n'),
                          onTap: () => _show(c.name),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              StateText(c.running ? l.stateRunning : l.stateStopped, on: c.running),
                              const SizedBox(width: 12),
                              _toggleButton(l, c),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _projects(l),
                const SizedBox(height: 12),
                Text(l.containerNote, style: const TextStyle(fontSize: 12, color: Pal.muted)),
              ],
            );
          }),
      ],
    );
  }
}
