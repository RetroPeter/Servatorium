import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/scope.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme.dart';
import '../widgets/common.dart';

/// Adresse und Konto einer NAS eingeben. Gespeichert wird erst, wenn sich dort DSM ausgewiesen
/// hat und die Anmeldung geklappt hat.
class ConnectPage extends StatefulWidget {
  const ConnectPage({super.key});

  @override
  State<ConnectPage> createState() => _ConnectPageState();
}

class _ConnectPageState extends State<ConnectPage> {
  final _address = TextEditingController();
  final _account = TextEditingController();
  final _password = TextEditingController();
  final _otp = TextEditingController();
  bool _busy = false;
  bool _needsCode = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_address, _account, _password, _otp]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _connect() async {
    final session = context.session;
    final code = _otp.text.trim();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await session.add(
        _address.text,
        _account.text.trim(),
        _password.text,
        otp: _needsCode && code.isNotEmpty ? code : null,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        if (needsOtp(e)) _needsCode = true;
        _error = errorText(context, e);
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset('assets/icon/app_icon.png', width: 88, height: 88, excludeFromSemantics: true),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Servatorium',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Text(
          l.connectSubtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: Pal.muted),
        ),
        const SizedBox(height: 28),
        TextField(
          controller: _address,
          keyboardType: TextInputType.url,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          style: const TextStyle(fontFamily: mono, fontSize: 15),
          decoration: InputDecoration(labelText: l.address, hintText: '192.168.178.30:5001'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _account,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.username],
          decoration: InputDecoration(labelText: l.account),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _password,
          obscureText: true,
          autofillHints: const [AutofillHints.password],
          onSubmitted: (_) => _busy ? null : _connect(),
          decoration: InputDecoration(labelText: l.password),
        ),
        if (_needsCode) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _otp,
            autofocus: true,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            onSubmitted: (_) => _busy ? null : _connect(),
            decoration: InputDecoration(labelText: l.otp),
          ),
          const SizedBox(height: 6),
          Text(l.otpHelp, style: const TextStyle(fontSize: 12, height: 1.45, color: Pal.muted)),
        ],
        if (_error != null) ...[
          const SizedBox(height: 14),
          Text(_error!, style: const TextStyle(fontSize: 14, color: Pal.bad)),
        ],
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _busy ? null : _connect,
          child: _busy
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l.connect),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.verified_user_outlined, size: 14, color: Pal.ok),
            const SizedBox(width: 6),
            Flexible(
              child: Text(l.savedAfterLogin, style: const TextStyle(fontSize: 12, color: Pal.muted)),
            ),
          ],
        ),
      ],
    );
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: AutofillGroup(
          // Mittig, solange Platz ist; mit Tastatur oder auf kleinen Bildschirmen wird gerollt
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight - 32),
                child: Center(
                  child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: form),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
