<p align="center">
  <img src="assets/icon/app_icon.png" width="160" alt="Servatorium">
</p>

<h1 align="center">Servatorium</h1>

<p align="center">🇩🇪 <a href="README.md">Deutsch</a> | 🇬🇧 <b>English</b></p>

<p align="center"><b>The state of your Synology NAS at a glance – app for Android and iOS. Free, no ads, no tracking.</b></p>

<p align="center"><a href="https://www.buymeacoffee.com/RetroPeter"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="60" width="217"></a></p>

**Servatorium** shows how your NAS is doing: drives, storage, load, services and logs.
It also covers the most important tasks: S.M.A.R.T. quick test, restart, shutdown and
starting or stopping containers. The app talks to DSM directly, no extra server needed.
It never accesses your files.

Written in Flutter. Currently for Synology DSM 7, tested on a DS2419+.

> The app is still being tested. Its texts are in German for now.

## Features

- **Device:** front view of the NAS with all bays and M.2 slots, state and temperature
  per drive; model, DSM version, uptime, clock, fans and UPS
- **Load:** processor, memory and network, refreshed every 10 seconds, with the history
  of the last 15 minutes
- **Storage:** all drives as a list, each with its own page (model, size, firmware,
  connection, remaining life, errors); storage pools, volumes and SSD cache
- **S.M.A.R.T.:** power-on hours, key values and all others on request, test history and
  a quick test with confirmation and progress
- **Services:** start and stop Container Manager containers and projects, packages with
  their state and available updates, scheduled tasks and users (display only)
- **Security:** DSM update, Security Advisor, certificate, DDNS, QuickConnect, shared
  folders and active connections
- **Logs:** the latest entries, filtered by warnings and errors
- **Restart and shutdown**, each only after confirmation
- **Several NAS:** as many devices as you like, sign-in with two-factor code too
- **Phone and tablet:** the same features; on tablets in portrait and landscape with a
  side rail and more details per page
- **Diagnosis:** the latest answers from the NAS to pass on when something goes wrong,
  with serial numbers, network addresses and identifiers masked

## Installation

The Android app is attached as an APK to the [latest release](https://github.com/RetroPeter/Servatorium/releases/latest).
The iOS app will follow.

### Requirements

- Synology NAS with **DSM 7**
- A DSM account in the **administrators** group. DSM only grants many details and all
  actions to administrators
- The NAS address with port, usually `https://<NAS>:5001` or on the home network
  `http://<NAS>:5000`. Without a scheme the app tries https first, then http

### Security

- **Unencrypted (http)** connections are only made to the home network and the VPN;
  everywhere else the app requires https. An untrusted certificate (self-signed, expired
  or for another name) is rejected, and the app does not fall back to http.
- A NAS is only saved once DSM has identified itself at the address and the sign-in has
  succeeded.
- The password is kept in the device's protected storage (Android Keystore, iOS Keychain).
- **Do not expose** DSM to the internet directly. Use a VPN when away from home.

## Privacy

The app only talks to your own NAS. It contains no ads, no usage analytics and no crash
reports. On the device it stores the address and username of each NAS, the password and
the device ID for two-factor sign-in. Removing a NAS deletes all of this; nothing changes
on the NAS itself.

## Building

Requires [Flutter](https://flutter.dev) (stable).

```
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## Project layout

```
lib/core/api.dart          the only way to the NAS (DSM Web API, sign-in, error codes)
lib/core/server_url.dart   address check: https everywhere, http only on the home network
lib/core/session.dart      saved NAS and the open connection
lib/core/repository.dart   all queries and commands sent to DSM
lib/core/models.dart       NAS data as fixed types
lib/data/nas.dart          state of one NAS, reloading and load history
lib/pages/                 pages for phone and tablet
lib/widgets/               device view, history, S.M.A.R.T., shared building blocks
lib/l10n/                  texts
test/                      tests of the interface, the models and the pages
testdata/                  test list for server addresses
```

## Intended use

Servatorium is a free, non-commercial open-source project. The apps are free as well,
without ads and without in-app purchases. Servatorium is not affiliated with Synology Inc.;
Synology and DSM are trademarks of Synology Inc. Please report bugs via the
[issues](https://github.com/RetroPeter/Servatorium/issues).

## Support

Servatorium is free. If you would like to support the project, I'd be happy about a coffee.

<p align="center"><a href="https://www.buymeacoffee.com/RetroPeter"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="60" width="217"></a></p>

## License

© 2026 Peter Schäfer (RetroPeter) · [www.RetroPeter.de](https://www.RetroPeter.de)

Servatorium is free software under the
[GNU Affero General Public License v3.0](LICENSE) (AGPL-3.0). Details are in
[`NOTICE.md`](NOTICE.md).

**Name and logo** "Servatorium", the logo and the app icon are excluded (AGPL-3.0,
section 7 c and e): anyone redistributing Servatorium must use their own name and logo
and must not present their version as the original.

Bundled third-party components keep their own licenses (overview in
[`NOTICE.md`](NOTICE.md)).
