import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme.dart';

/// Fehlercode als lesbarer Satz. Texte stehen nur in der App, nie im Code der Verbindung.
String errorText(BuildContext context, Object e) {
  final l = L.of(context);
  if (e is! ApiException) return l.errUnexpected('$e');
  return switch (e.code) {
    'network' => l.errNetwork,
    'invalid_credentials' => l.errCredentials,
    'account_disabled' => l.errAccountDisabled,
    'forbidden' => l.errForbidden,
    'otp_required' => l.errOtpRequired,
    'otp_enforced' => l.errOtpEnforced,
    'otp_wrong' => l.errOtpWrong,
    'blocked' => l.errBlocked,
    'password_expired' => l.errPasswordExpired,
    'invalid_url' => l.errInvalidUrl,
    'https_required' => l.errHttpsRequired,
    'certificate_untrusted' => l.errCertificate,
    'wrong_server' => l.errWrongServer,
    'not_supported' => l.errNotSupported,
    // 117: DSM führt den Befehl gerade nicht aus
    'dsm_117' => l.errRefused,
    _ => l.errUnknown(e.code),
  };
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

void showError(BuildContext context, Object e) => showMessage(context, errorText(context, e));

/// Karte mit Rahmen, die Grundfläche aller Abschnitte
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Pal.card,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: Pal.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// Zeile in einer Karte: links der Name, rechts ein Wert oder Knopf. Ab der zweiten Zeile mit Trennlinie.
class PanelRow extends StatelessWidget {
  const PanelRow({
    super.key,
    required this.title,
    this.leading,
    this.detail,
    this.trailing,
    this.first = false,
    this.selected = false,
    this.onTap,
  });

  final Widget? leading;
  final Widget title;
  final String? detail;
  final Widget? trailing;
  final bool first;

  /// Steht rechts daneben gerade im Einzelnen (breite Ansicht)
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Pal.line : null,
          border: first ? null : const Border(top: BorderSide(color: Pal.line)),
        ),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  DefaultTextStyle.merge(
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                    child: title,
                  ),
                  if (detail != null && detail!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        detail!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: Pal.muted),
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          ],
        ),
      ),
    ),
  );
}

/// Zustand als Punkt mit Wort. Ein aktiver Zustand ist rund und farbig, ein ruhender eckig und grau:
/// so unterscheidet er sich nicht nur durch die Farbe.
/// Leuchtpunkt. Eckig heißt „auffällig“: Der Zustand hängt nicht allein an der Farbe.
class Led extends StatelessWidget {
  const Led(this.color, {super.key, this.square = false});

  final Color color;
  final bool square;

  @override
  Widget build(BuildContext context) => Container(
    width: 8,
    height: 8,
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(square ? 1 : 4)),
  );
}

class StateText extends StatelessWidget {
  const StateText(this.text, {super.key, required this.on, this.color = Pal.ok});

  final String text;
  final bool on;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = on ? color : Pal.muted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(on ? 4 : 2)),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c),
        ),
      ],
    );
  }
}

/// Füllstandsbalken; [value] von 0 bis 1
class Meter extends StatelessWidget {
  const Meter(this.value, {super.key, this.color = Pal.text, this.height = 4});

  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height / 2),
    child: LinearProgressIndicator(
      value: value.clamp(0, 1).toDouble(),
      minHeight: height,
      color: color,
      backgroundColor: Pal.line,
    ),
  );
}

/// Kleine Überschrift über einem Abschnitt
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(text.toUpperCase(), style: const TextStyle(fontSize: 12, letterSpacing: 1, color: Pal.muted)),
        if (trailing != null) Text(trailing!, style: const TextStyle(fontSize: 12, color: Pal.muted)),
      ],
    ),
  );
}

/// Warum ein Abschnitt nicht geladen werden konnte
class SectionError extends StatelessWidget {
  const SectionError(this.error, {super.key});

  final Object error;

  @override
  Widget build(BuildContext context) => Panel(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.error_outline, size: 18, color: Pal.bad),
        const SizedBox(width: 10),
        Expanded(
          child: Text(errorText(context, error), style: const TextStyle(fontSize: 13, color: Pal.muted)),
        ),
      ],
    ),
  );
}

/// Leerer Zustand oder Fehler mit Erklärung
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.text});

  final IconData icon;
  final String title;
  final String? text;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
    child: Column(
      children: [
        Icon(icon, size: 30, color: Pal.muted),
        const SizedBox(height: 10),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
        ),
        if (text != null) ...[
          const SizedBox(height: 6),
          Text(
            text!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Pal.muted),
          ),
        ],
      ],
    ),
  );
}

/// Rückfrage von unten vor einer Aktion an der NAS; liefert true bei Zustimmung.
Future<bool> confirmSheet(
  BuildContext context, {
  required String title,
  required String text,
  required String yes,
  bool danger = false,
}) async {
  final l = L.of(context);
  final agreed = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Pal.card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Text(text, style: const TextStyle(fontSize: 14, height: 1.45, color: Pal.muted)),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(backgroundColor: danger ? Pal.bad : Pal.text, foregroundColor: Pal.ground),
              child: Text(yes),
            ),
            const SizedBox(height: 10),
            OutlinedButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          ],
        ),
      ),
    ),
  );
  return agreed == true;
}

/// „normal“ heißt bei DSM in Ordnung; alles andere wird so gezeigt, wie die NAS es meldet.
String stateText(L l, String raw) => raw == 'normal' ? l.healthy : raw;

class Loading extends StatelessWidget {
  const Loading({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(28),
    child: Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))),
  );
}

/// Ein Abschnitt zeigt seinen Fehler, solange er lädt einen Kreis, sonst den Inhalt.
/// Nach einem Fehler erscheinen keine alten Werte, die wie aktuelle aussähen.
Widget sectionOr<T extends Object>(Object? error, T? value, Widget Function(T value) build) =>
    error != null ? SectionError(error) : (value == null ? const Loading() : build(value));

/// Tablet (kürzere Seite ab 600 Punkten): Leiste links, Seiten mit Liste und Einzelheiten nebeneinander.
/// Ein quer gehaltenes Telefon bleibt beim Aufbau fürs Telefon.
bool isWide(BuildContext context) => MediaQuery.sizeOf(context).shortestSide >= 600;

/// Tablet quer: Platz für drei Spalten
bool isLandscape(BuildContext context) => isWide(context) && MediaQuery.sizeOf(context).width >= 1100;

/// Seiteninhalt als Liste: nach unten ziehen lädt neu; auf breiten Geräten bleibt die Spalte schmal,
/// außer eine Seite legt ihre Spalten selbst an ([maxWidth] ohne Grenze).
class PageList extends StatelessWidget {
  const PageList({super.key, required this.onRefresh, required this.children, this.maxWidth = 640});

  final Future<void> Function() onRefresh;
  final double maxWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh,
    child: Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: maxWidth.isFinite ? 16 : 20, vertical: 16),
          itemCount: children.length,
          itemBuilder: (_, i) => children[i],
          separatorBuilder: (_, _) => const SizedBox(height: 12),
        ),
      ),
    ),
  );
}

/// Name und Wert; ein fehlender oder leerer Wert lässt die Zeile weg
typedef Fact = (String, String?);

/// Karte mit Überschrift und einer Liste von Angaben
class FactsPanel extends StatelessWidget {
  const FactsPanel({super.key, required this.title, required this.facts, this.trailing, this.footer});

  final String title;
  final List<Fact> facts;
  final Widget? trailing;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            ),
            ?trailing,
          ],
        ),
        const SizedBox(height: 8),
        FactRows(facts),
        ?footer,
      ],
    ),
  );
}

/// Die Zeilen „Name – Wert“ einer Karte
class FactRows extends StatelessWidget {
  const FactRows(this.facts, {super.key});

  final List<Fact> facts;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (name, value) in facts)
        if (value != null && value.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 130,
                  child: Text(name, style: const TextStyle(fontSize: 13, color: Pal.muted)),
                ),
                Expanded(
                  child: Text(value, style: const TextStyle(fontFamily: mono, fontSize: 13)),
                ),
              ],
            ),
          ),
    ],
  );
}
