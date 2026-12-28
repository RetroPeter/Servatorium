import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/models.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Belegung eines Volumes mit Zustand
class VolumePanel extends StatelessWidget {
  const VolumePanel(this.volume, {super.key, this.facts = const []});

  final Volume volume;

  /// Weitere Angaben unter der Belegung
  final List<Fact> facts;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final locale = l.localeName;
    final color = !volume.healthy ? Pal.bad : (volume.nearlyFull ? Pal.warn : Pal.ok);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l.volume(volume.number), style: const TextStyle(fontSize: 13, color: Pal.muted)),
              ),
              StateText(
                volume.healthy && volume.nearlyFull ? l.nearlyFull : stateText(l, volume.status),
                on: true,
                color: color,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            formatPercent(volume.percent, locale),
            style: const TextStyle(fontFamily: mono, fontSize: 30, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 10),
          Meter(volume.percent / 100, color: volume.healthy && !volume.nearlyFull ? Pal.text : color, height: 6),
          const SizedBox(height: 10),
          Text(
            l.freeOf(formatBytes(volume.free, locale), formatBytes(volume.total, locale)),
            style: const TextStyle(fontSize: 13, color: Pal.muted),
          ),
          if (facts.isNotEmpty) ...[const Divider(height: 24, color: Pal.line), FactRows(facts)],
        ],
      ),
    );
  }
}
