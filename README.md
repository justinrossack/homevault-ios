# homevault für iPhone

iPhone-App für den homevault-Server: automatisches Foto-Backup, Fotos ansehen, Dateien durchsuchen, Server-Status.
Nur für die Familie, ohne App Store und ohne TestFlight.

## Funktionen

- **Backup**: neue Fotos und Videos automatisch nach `Privat/iPhone/<Jahr>/<Monat>`. Live Photos bleiben Live Photos (Foto + `.MOV` mit gleichem Namen). Was schon auf dem Server liegt, wird übersprungen. Optionen: nur im WLAN, Videos ja/nein, erst ab einem Datum.
- **Fotos**: Zeitleiste, Favoriten, Alben, Vollbild mit Zoom, Videos, Live Photos (LIVE gedrückt halten), Teilen/Sichern.
- **Dateien**: Privat/Gemeinsam durchsuchen, Vorschau (PDF, Office, Bilder, Videos …), hochladen, neuer Ordner, in den Papierkorb.
- **Server**: Speicherplatz, Festplatten-Spiegel, Server-Backups (für Admins), Ablaufdatum der Installation.

## Privat an die Familie verteilen (Ad Hoc)

Der Quellcode ist öffentlich. Signierte Familien-Builds bleiben privat: Eine Ad-Hoc-IPA kann die Geräte-IDs registrierter iPhones enthalten. IPA und Signaturprofil nicht in Git, GitHub Pages oder öffentliche Releases hochladen.

1. In Xcode den Apple-Developer-Account hinzufügen und im Target HomeVault unter **Signing & Capabilities** das bestehende Team wählen.
2. Das Familien-iPhone im Apple Developer-Account registrieren. Die bestehende Bundle-ID für Updates beibehalten.
3. `scripts/release.sh` ausführen. Die IPA landet lokal unter `build/release/`. Das Skript veröffentlicht nichts.
4. Das registrierte iPhone am Mac anschließen und die IPA mit Xcode oder Apple Configurator installieren. Ein bestehendes HomeVault für den Update-Test nicht vorher löschen.

Der frühere öffentliche Installationslink und automatische Updates darüber sind außer Betrieb. Bereits installierte Versionen werden durch die Entfernung nicht deinstalliert. Rechtzeitig vor Ablauf des aktuellen Signaturprofils lokal neu installieren bzw. aktualisieren.

## Hinweise zum Backup

- iOS bestimmt, wann Apps im Hintergrund laufen dürfen: zwischendurch kurz, länger nachts beim Laden im WLAN.
  Den ersten großen Abgleich am besten mit geöffneter App und Ladekabel machen (der Bildschirm bleibt dabei an).
- Ab iOS 26 läuft „Jetzt sichern“ auch weiter, wenn man die App verlässt (mit Fortschritt in der Systemanzeige).
- Der Server ist nur im Heimnetz erreichbar. Für unterwegs: WireGuard oder Tailscale, dann die VPN-Adresse eintragen und „Nur im WLAN“ ggf. ausschalten.
- Die App merkt sich gesicherte Fotos lokal. „Abgleich zurücksetzen“ prüft alles erneut, ohne doppelt hochzuladen.

## Entwickeln

```bash
xcodebuild -project HomeVault.xcodeproj -scheme HomeVault -destination 'platform=iOS Simulator,name=iPhone 18 Pro' build
```

Debug-Builds im Simulator können die Login-Felder per Umgebungsvariable vorbelegen:
`SIMCTL_CHILD_HV_SERVER=localhost:8080 SIMCTL_CHILD_HV_USER=… SIMCTL_CHILD_HV_PASSWORD=… xcrun simctl launch booted de.justinrossack.homevault`

