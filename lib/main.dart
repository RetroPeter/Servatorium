import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import 'core/scope.dart';
import 'core/session.dart';
import 'l10n/app_localizations.dart';
import 'pages/servers_page.dart';
import 'pages/shell.dart';
import 'theme/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_bundledLicenses);
  runApp(ServatoriumApp(session: await Session.load()));
}

/// Lizenzen mitgelieferter Bestandteile, die kein Dart-Paket sind
Stream<LicenseEntry> _bundledLicenses() async* {
  yield LicenseEntryWithLineBreaks(const [
    'IBM Plex Sans',
    'IBM Plex Mono',
  ], await rootBundle.loadString('assets/licenses/OFL-IBMPlex.txt'));
}

class ServatoriumApp extends StatelessWidget {
  const ServatoriumApp({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) => AppScope(
    session: session,
    child: MaterialApp(
      title: 'Servatorium',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      supportedLocales: L.supportedLocales,
      localizationsDelegates: [L.delegate, ...GlobalMaterialLocalizations.delegates],
      home: const _Home(),
    ),
  );
}

/// Die Liste der Server, oder die geöffnete NAS
class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) {
    final nas = context.session.nas;
    return nas == null ? const ServersPage() : Shell(key: ValueKey(nas.server.id), nas: nas);
  }
}
