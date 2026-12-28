import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/models.dart';
import '../core/repository.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme.dart';
import 'common.dart';

/// S.M.A.R.T. eines Laufwerks: Betriebsstunden, letzter Test, der Schnelltest und die einzelnen Werte.
/// Lädt beim Öffnen selbst; läuft ein Test, fragt es alle paar Sekunden den Stand ab.
class SmartPanel extends StatefulWidget {
  const SmartPanel({super.key, required this.repo, required this.disk});

  final Repository repo;
  final Disk disk;

  @override
  State<SmartPanel> createState() => _SmartPanelState();
}

class _SmartPanelState extends State<SmartPanel> {
  SmartHealth? _health;
  SmartTest? _test;
  Object? _error;
  Timer? _poll;
  bool _all = false;

  static const _pollEvery = Duration(seconds: 5);

  /// Die Werte, an denen sich ein sterbendes Laufwerk zuerst zeigt; die übrigen erst auf Wunsch
  static const _key = {'5', '187', '197', '198', '199'};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  /// Werte und Teststand getrennt: scheitert einer, steht der andere trotzdem da
  Future<void> _load() async {
    Object? error;
    SmartHealth? health;
    SmartTest? test;
    await Future.wait([
      () async {
        try {
          health = await widget.repo.smartHealth(widget.disk);
        } catch (e) {
          error ??= e;
        }
      }(),
      () async {
        try {
          test = await widget.repo.smartTest(widget.disk);
        } catch (e) {
          error ??= e;
        }
      }(),
    ]);
    if (!mounted) return;
    setState(() {
      _health = health ?? _health;
      _test = test ?? _test;
      _error = error;
    });
    if (test case final t?) _follow(t);
  }

  /// Während eines Tests regelmäßig nachfragen, danach einmal alles neu laden
  void _follow(SmartTest test) {
    if (!test.running) return;
    _poll ??= Timer.periodic(_pollEvery, (_) async {
      try {
        final t = await widget.repo.smartTest(widget.disk);
        if (!mounted) return;
        setState(() => _test = t);
        if (!t.running) {
          _poll?.cancel();
          _poll = null;
          await _load();
        }
      } catch (_) {
        // Eine verpasste Abfrage holt die nächste nach
      }
    });
  }

  Future<void> _start() async {
    final l = L.of(context);
    final agreed = await confirmSheet(
      context,
      title: l.quickTestTitle(widget.disk.name),
      text: l.quickTestText,
      yes: l.quickTestYes,
    );
    if (!agreed || !mounted) return;
    try {
      await widget.repo.startSmartTest(widget.disk);
    } catch (e) {
      if (mounted) showError(context, e);
      return;
    }
    if (!mounted) return;
    showMessage(context, l.quickTestStarted);
    setState(() => _test = const SmartTest(running: true));
    _follow(_test!);
  }

  String? _lastTest(L l) => switch (_test) {
    null => null,
    SmartTest(running: true) => null,
    SmartTest(lastTime: '') => l.noTestYet,
    final t => '${t.lastPassed ? l.testPassed : t.lastResult} · ${t.lastTime}',
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final test = _test;
    final running = test?.running ?? false;
    final attributes = _health?.attributes ?? const <SmartAttribute>[];
    final shown = _all ? attributes : attributes.where((a) => _key.contains(a.id) || !a.ok).toList();
    return FactsPanel(
      title: l.smartTitle,
      facts: [
        (
          l.powerOnHours,
          switch (_health?.powerOnHours) {
            final h? => l.hoursValue(NumberFormat.decimalPattern(l.localeName).format(h)),
            null => null,
          },
        ),
        (l.lastTest, _lastTest(l)),
      ],
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(errorText(context, _error!), style: const TextStyle(fontSize: 12, color: Pal.bad)),
            ),
          if (running) ...[
            const SizedBox(height: 10),
            Text(
              test?.remain == null ? l.testRunning : l.testRemain(test!.remain!),
              style: const TextStyle(fontSize: 13, color: Pal.muted),
            ),
            const SizedBox(height: 6),
            Meter(test?.remain == null ? 0 : (100 - test!.remain!) / 100),
          ],
          const SizedBox(height: 12),
          OutlinedButton(onPressed: running || test == null ? null : _start, child: Text(l.startQuickTest)),
          if (attributes.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(l.smartValues, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            for (final a in shown)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        a.name.replaceAll('_', ' '),
                        style: TextStyle(fontSize: 13, color: a.ok ? Pal.muted : Pal.bad),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      a.raw,
                      style: TextStyle(fontFamily: mono, fontSize: 13, color: a.ok ? Pal.text : Pal.bad),
                    ),
                  ],
                ),
              ),
            if (shown.length < attributes.length || _all)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => setState(() => _all = !_all),
                  child: Text(_all ? l.showLess : l.showAllValues(attributes.length)),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
