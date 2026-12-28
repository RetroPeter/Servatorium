import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import '../data/nas.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme.dart';
import '../widgets/common.dart';

/// Zeigt die letzten Antworten der NAS zum Kopieren, wenn etwas nicht stimmt, und fragt auf Wunsch
/// weitere Angaben ab, die die App noch nicht anzeigt.
class DiagnosePage extends StatelessWidget {
  const DiagnosePage({super.key, required this.nas});

  final Nas nas;

  Future<void> _explore(BuildContext context) async {
    final l = L.of(context);
    await nas.explore();
    if (context.mounted) showMessage(context, l.exploreDone);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return ListenableBuilder(
      listenable: nas,
      builder: (context, _) {
        final text = nas.diagnosis();
        return Scaffold(
          appBar: AppBar(
            title: Text(l.diagnosis),
            actions: [
              IconButton(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: text));
                  if (context.mounted) showMessage(context, l.copied);
                },
                tooltip: l.copy,
                icon: const Icon(Icons.copy),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(l.diagnosisText, style: const TextStyle(fontSize: 13, height: 1.45, color: Pal.muted)),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: nas.exploring == null ? () => _explore(context) : null,
                child: Text(switch (nas.exploring) {
                  (final done, final total) => l.exploreProgress(done, total),
                  null => l.explore,
                }),
              ),
              const SizedBox(height: 8),
              Text(l.exploreText, style: const TextStyle(fontSize: 12, height: 1.45, color: Pal.muted)),
              const SizedBox(height: 12),
              SelectableText(text, style: const TextStyle(fontFamily: mono, fontSize: 11, height: 1.4)),
            ],
          ),
        );
      },
    );
  }
}
