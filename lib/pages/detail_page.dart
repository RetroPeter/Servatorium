import 'package:material_ui/material_ui.dart';

import '../data/nas.dart';
import '../widgets/common.dart';

/// Unterseite der geöffneten NAS: Titel, Zurück und ein Inhalt, der mit der NAS neu aufgebaut wird.
class DetailPage extends StatelessWidget {
  const DetailPage({super.key, required this.nas, required this.title, required this.children});

  final Nas nas;
  final String title;
  final List<Widget> Function(BuildContext context) children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: ListenableBuilder(
      listenable: nas,
      builder: (context, _) => PageList(onRefresh: nas.refresh, children: children(context)),
    ),
  );
}
