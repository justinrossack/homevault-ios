#!/usr/bin/env bash
# Baut eine Ad-Hoc-IPA für registrierte Familiengeräte. Kein Upload.
set -euo pipefail

cd "$(dirname "$0")/.."
PROJECT=HomeVault.xcodeproj
SCHEME=HomeVault
die() { echo "Fehler: $*" >&2; exit 1; }

# Archiv, Export und signiertes Profil bleiben auf diesem Mac.
umask 077
mkdir -p build/release
OUT=$(mktemp -d build/release/HomeVault.XXXXXXXX)
BUILD=$(date +%Y%m%d%H%M)

SETTINGS=$(xcodebuild -showBuildSettings -project "$PROJECT" -target "$SCHEME" -configuration Release)
TEAM=$(awk '$1 == "DEVELOPMENT_TEAM" && $2 == "=" { print $3; exit }' <<< "$SETTINGS")
[[ -n "$TEAM" && "$TEAM" =~ ^[A-Z0-9]+$ ]] || die "Kein gültiges Team gesetzt. In Xcode: Signing & Capabilities → Team."

xcodebuild archive \
  -project "$PROJECT" -scheme "$SCHEME" -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "$OUT/HomeVault.xcarchive" \
  -allowProvisioningUpdates \
  CURRENT_PROJECT_VERSION="$BUILD" \
  HV_UPDATE_URL=
[[ -d "$OUT/HomeVault.xcarchive" ]] || die "Archiv fehlt."

cat > "$OUT/ExportOptions.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key><string>release-testing</string>
  <key>teamID</key><string>$TEAM</string>
  <key>signingStyle</key><string>automatic</string>
  <key>thinning</key><string>&lt;none&gt;</string>
  <key>compileBitcode</key><false/>
</dict>
</plist>
EOF

xcodebuild -exportArchive \
  -archivePath "$OUT/HomeVault.xcarchive" \
  -exportPath "$OUT/export" \
  -exportOptionsPlist "$OUT/ExportOptions.plist" \
  -allowProvisioningUpdates

shopt -s nullglob
ipas=("$OUT"/export/*.ipa)
[[ ${#ipas[@]} -eq 1 && -s "${ipas[0]}" ]] || die "Erwartet wurde genau eine nicht leere IPA."
printf '\nLokale Familien-IPA: %s\nNicht hochladen. Installation über Xcode oder Apple Configurator auf einem registrierten iPhone.\n' "$PWD/${ipas[0]}"

