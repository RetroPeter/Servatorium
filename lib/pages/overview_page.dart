import 'package:material_ui/material_ui.dart';

import '../core/models.dart';
import '../data/nas.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme.dart';
import '../widgets/common.dart';
import '../widgets/device_view.dart';
import '../widgets/volume_panel.dart';
import 'entries_page.dart';
import 'overview_cards.dart';
import 'overview_parts.dart';
import 'overview_tablet.dart';

/// Bereich „Gerät“: das Gerätebild, Belegung, Auslastung und die Steuerung.
class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key, required this.nas, required this.onDisk, required this.onContainers});

  final Nas nas;
  final void Function(Disk disk) onDisk;
  final VoidCallback onContainers;

  @override
  Widget build(BuildContext context) {
    if (isWide(context)) return TabletOverview(nas: nas, onDisk: onDisk, onContainers: onContainers);
    final l = L.of(context);
    return PageList(
      onRefresh: nas.refresh,
      children: [
        sectionOr(
          nas.errors[Part.storage],
          nas.storage,
          (storage) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: StateText(
                  storage.healthy ? l.allGood : l.problem,
                  on: true,
                  color: storage.healthy ? Pal.ok : Pal.bad,
                ),
              ),
              DeviceView(
                storage: storage,
                device: nas.device,
                utilization: nas.utilization,
                links: nas.links,
                onDisk: onDisk,
              ),
              for (final v in storage.volumes) Padding(padding: const EdgeInsets.only(top: 12), child: VolumePanel(v)),
            ],
          ),
        ),
        UsageTiles(nas: nas),
        HistoryCard(nas: nas),
        MessagesCard(nas: nas),
        SecurityCard(nas: nas),
        Panel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              PanelRow(
                first: true,
                title: Text(l.containers),
                onTap: onContainers,
                trailing: Summary(containersSummary(l, nas)),
              ),
              PanelRow(
                title: Text(l.tasks),
                onTap: () => openPage(
                  context,
                  EntriesPage(
                    nas: nas,
                    part: Part.tasks,
                    entries: () => taskEntries(l, nas),
                    title: l.tasks,
                    note: l.tasksNote,
                  ),
                ),
                trailing: Summary(entriesSummary(l, nas.tasks?.map((t) => t.enabled))),
              ),
              PanelRow(
                title: Text(l.users),
                onTap: () => openPage(
                  context,
                  EntriesPage(
                    nas: nas,
                    part: Part.users,
                    entries: () => userEntries(nas),
                    title: l.users,
                    note: l.usersNote,
                  ),
                ),
                trailing: Summary(entriesSummary(l, nas.users?.map((u) => u.active))),
              ),
            ],
          ),
        ),
        ConnectionsCard(nas: nas),
        PowerButtons(nas: nas),
      ],
    );
  }
}
