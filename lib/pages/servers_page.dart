import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/models.dart';
import '../core/scope.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme.dart';
import '../widgets/common.dart';
import 'connect_page.dart';

/// Die gespeicherten NAS-Geräte. Antippen meldet an und öffnet die Übersicht.
class ServersPage extends StatefulWidget {
  const ServersPage({super.key});

  @override
  State<ServersPage> createState() => _ServersPageState();
}

class _ServersPageState extends State<ServersPage> {
  /// Kennung der NAS, die gerade geöffnet wird
  String? _opening;

  Future<void> _open(Server server, {String? otp}) async {
    final session = context.session;
    setState(() => _opening = server.id);
    try {
      await session.open(server, otp: otp);
    } catch (e) {
      if (!mounted) return;
      final needsCode = otp == null && needsOtp(e);
      final code = needsCode ? await askCode(context) : null;
      if (!mounted) return;
      if (code != null) return _open(server, otp: code);
      if (!needsCode) showError(context, e);
    } finally {
      if (mounted) setState(() => _opening = null);
    }
  }

  Future<void> _remove(Server server) async {
    final l = L.of(context);
    final session = context.session;
    final agreed = await confirmSheet(
      context,
      title: l.removeServerTitle(server.name),
      text: l.removeServerText,
      yes: l.remove,
      danger: true,
    );
    if (agreed) await session.remove(server);
  }

  void _add() => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ConnectPage()));

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final servers = context.session.servers;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('SERVATORIUM', style: TextStyle(fontSize: 12, letterSpacing: 1, color: Pal.muted)),
                      Text(l.myServers, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                IconButton.filled(
                  onPressed: _add,
                  tooltip: l.addServer,
                  iconSize: 24,
                  style: IconButton.styleFrom(
                    backgroundColor: Pal.text,
                    foregroundColor: Pal.ground,
                    minimumSize: const Size(48, 48),
                  ),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (servers.isEmpty) EmptyState(icon: Icons.dns_outlined, title: l.noServers, text: l.noServersText),
            for (final s in servers)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Panel(
                  onTap: _opening == null ? () => _open(s) : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4),
                                Text(
                                  '${s.host} · ${s.account}',
                                  style: const TextStyle(fontFamily: mono, fontSize: 13, color: Pal.muted),
                                ),
                              ],
                            ),
                          ),
                          if (_opening == s.id)
                            const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
                            )
                          else
                            IconButton(
                              onPressed: _opening == null ? () => _remove(s) : null,
                              tooltip: l.remove,
                              color: Pal.muted,
                              icon: const Icon(Icons.delete_outline),
                            ),
                        ],
                      ),
                      const Divider(height: 24, color: Pal.line),
                      Row(
                        children: [
                          Icon(s.encrypted ? Icons.lock_outline : Icons.home_outlined, size: 16, color: Pal.muted),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              s.encrypted ? l.encrypted : l.ownNetwork,
                              style: const TextStyle(fontSize: 12, color: Pal.muted),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: _add,
              icon: const Icon(Icons.add),
              label: Text(servers.isEmpty ? l.addServer : l.addAnother),
            ),
            const SizedBox(height: 24),
            Text(
              l.credentialsStay,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Pal.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fragt den Zwei-Faktor-Code ab; liefert ihn oder null.
Future<String?> askCode(BuildContext context) async {
  final l = L.of(context);
  final field = TextEditingController();
  final code = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.otp),
      content: TextField(
        controller: field,
        autofocus: true,
        keyboardType: TextInputType.number,
        onSubmitted: (v) => Navigator.pop(ctx, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
        TextButton(onPressed: () => Navigator.pop(ctx, field.text), child: Text(l.ok)),
      ],
    ),
  );
  field.dispose();
  final trimmed = code?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
