<p align="center">
  <img src="assets/icon/app_icon.png" width="160" alt="Servatorium">
</p>

<h1 align="center">Servatorium</h1>

<p align="center">🇩🇪 <b>Deutsch</b> | 🇬🇧 <a href="README.en.md">English</a></p>

<p align="center"><b>Zustand deiner Synology NAS auf einen Blick – App für Android und iOS. Kostenlos, ohne Werbung, ohne Tracking.</b></p>

<p align="center"><a href="https://www.buymeacoffee.com/RetroPeter"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="60" width="217"></a></p>

**Servatorium** zeigt, wie es deiner NAS geht: Laufwerke, Speicher, Auslastung,
Dienste und Protokolle. Dazu kommen die wichtigsten Handgriffe wie S.M.A.R.T.-Schnelltest,
Neustart, Herunterfahren und Container starten oder stoppen. Die App spricht direkt mit
DSM, ein eigener Server ist nicht nötig. Auf deine Dateien greift sie nicht zu.

Geschrieben in Flutter. Derzeit für Synology DSM 7, getestet an einer DS2419+.

> Die App ist noch in der Testphase.

## Funktionen

- **Gerät:** Vorderansicht der NAS mit allen Schächten und M.2-Steckplätzen, Zustand und
  Temperatur je Laufwerk; Modell, DSM-Version, Laufzeit, Uhrzeit, Lüfter und USV
- **Auslastung:** Prozessor, Arbeitsspeicher und Netzwerk, alle 10 Sekunden neu, mit
  Verlauf der letzten 15 Minuten
- **Speicher:** alle Laufwerke als Liste, jedes mit eigener Seite (Modell, Größe, Firmware,
  Anschluss, Restlebensdauer, Fehler); Speicherpools, Volumes und SSD-Cache
- **S.M.A.R.T.:** Betriebsstunden, wichtige Werte und alle übrigen auf Wunsch, Verlauf der
  Tests und Schnelltest mit Rückfrage und Fortschritt
- **Dienste:** Container und Projekte des Container Managers starten und stoppen, Pakete mit
  Zustand und verfügbaren Updates, geplante Aufgaben und Benutzer (nur Anzeige)
- **Sicherheit:** DSM-Update, Sicherheitsberater, Zertifikat, DDNS, QuickConnect,
  Freigaben und aktive Verbindungen
- **Protokolle:** die neuesten Einträge, gefiltert nach Warnungen und Fehlern
- **Neustart und Herunterfahren**, jeweils erst nach Rückfrage
- **Mehrere NAS:** beliebig viele Geräte, Anmeldung auch mit Zwei-Faktor-Code
- **Telefon und Tablet:** dieselben Funktionen; auf dem Tablet im Hoch- und Querformat
  mit Leiste links und mehr Angaben je Seite
- **Diagnose:** die letzten Antworten der NAS zum Weitergeben bei Fehlern, Seriennummern,
  Netzadressen und Kennungen unkenntlich

## Installieren

Die Android-App liegt als APK am [neuesten Release](https://github.com/RetroPeter/Servatorium/releases/latest).
Die iOS-App folgt.

### Voraussetzungen

- Synology NAS mit **DSM 7**
- Ein DSM-Konto in der Gruppe **administrators**. Viele Angaben und alle Aktionen gibt DSM
  nur Administratoren frei
- Adresse der NAS mit Port, meist `https://<NAS>:5001` oder im eigenen Netz
  `http://<NAS>:5000`. Ohne Schema versucht die App erst https, dann http

### Sicherheit

- **Unverschlüsselt (http)** verbindet die App nur ins eigene Netz und ins VPN, überall
  sonst verlangt sie https. Ein nicht vertrauenswürdiges Zertifikat (selbst ausgestellt,
  abgelaufen oder für einen anderen Namen) lehnt sie ab und weicht nicht auf http aus.
- Gespeichert wird eine NAS erst, wenn sich unter der Adresse DSM ausgewiesen hat und die
  Anmeldung geklappt hat.
- Das Passwort liegt im geschützten Speicher des Geräts (Android Keystore, iOS-Schlüsselbund).
- DSM **nicht direkt ins Internet** freigeben. Für unterwegs ein VPN nutzen.

## Datenschutz

Die App spricht nur mit deiner eigenen NAS. Sie enthält keine Werbung, keine
Nutzungsanalyse und keine Absturzberichte. Auf dem Gerät speichert sie die Adresse und den
Benutzernamen jeder NAS, das Passwort und die Gerätekennung für die Zwei-Faktor-Anmeldung.
Beim Entfernen einer NAS wird all das gelöscht; an der NAS selbst ändert sich nichts.

## Selbst bauen

Voraussetzung ist [Flutter](https://flutter.dev) (stable).

```
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## Projektaufbau

```
lib/core/api.dart          einziger Weg zur NAS (DSM Web API, Anmeldung, Fehlercodes)
lib/core/server_url.dart   Adresse prüfen: https überall, http nur im eigenen Netz
lib/core/session.dart      gespeicherte NAS und geöffnete Verbindung
lib/core/repository.dart   alle Abfragen und Befehle an DSM
lib/core/models.dart       Angaben der NAS als feste Typen
lib/data/nas.dart          Stand einer NAS, Neuladen und Verlauf der Auslastung
lib/pages/                 Seiten für Telefon und Tablet
lib/widgets/               Gerätebild, Verlauf, S.M.A.R.T., gemeinsame Bausteine
lib/l10n/                  Texte
test/                      Tests der Schnittstelle, der Modelle und der Seiten
testdata/                  Prüfliste für Serveradressen
```

## Zweckbestimmung

Servatorium ist ein kostenloses, nicht-kommerzielles Open-Source-Projekt. Die Apps sind
ebenfalls kostenlos, ohne Werbung und ohne In-App-Käufe. Servatorium steht in keiner
Verbindung zu Synology Inc.; Synology und DSM sind Marken der Synology Inc. Fehler bitte über die
[Issues](https://github.com/RetroPeter/Servatorium/issues) melden.

## Unterstützen

Servatorium ist kostenlos und frei. Wenn du das Projekt unterstützen willst, freue ich
mich über einen Kaffee.

<p align="center"><a href="https://www.buymeacoffee.com/RetroPeter"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="60" width="217"></a></p>

## Lizenz

© 2026 Peter Schäfer (RetroPeter) · [www.RetroPeter.de](https://www.RetroPeter.de)

Servatorium ist freie Software unter der
[GNU Affero General Public License v3.0](LICENSE) (AGPL-3.0). Einzelheiten stehen in
[`NOTICE.md`](NOTICE.md).

**Name und Logo** „Servatorium“, das Logo und das App-Symbol sind davon ausgenommen
(AGPL-3.0, Abschnitt 7 c und e): Wer Servatorium weitergibt, muss einen eigenen Namen und
ein eigenes Logo verwenden und darf seine Fassung nicht als das Original ausgeben.

Enthaltene Bestandteile Dritter behalten ihre eigenen Lizenzen (Übersicht in
[`NOTICE.md`](NOTICE.md)).
