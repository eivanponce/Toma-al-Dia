#!/usr/bin/env bash
# Compila la versión final y la sube a App Store Connect con la cuenta de Xcode (spec 006, RF-4 y RF-14).
# Uso: ./scripts/subir-version.sh
set -euo pipefail
cd "$(dirname "$0")/.."
./scripts/verificar.sh
SALIDA="${TMPDIR:-/tmp}/tomaaldia-archivo"; rm -rf "$SALIDA"; mkdir -p "$SALIDA"
cat > "$SALIDA/ExportOptions.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>method</key><string>app-store-connect</string>
	<key>destination</key><string>upload</string>
	<key>teamID</key><string>WVFGV5D7N2</string>
	<key>signingStyle</key><string>automatic</string>
	<key>uploadSymbols</key><true/>
	<key>manageAppVersionAndBuildNumber</key><false/>
</dict>
</plist>
PLIST
xcodebuild -project TomaAlDia.xcodeproj -scheme TomaAlDia -configuration Release \
  -destination "generic/platform=iOS" -archivePath "$SALIDA/TomaAlDia.xcarchive" -allowProvisioningUpdates archive
xcodebuild -exportArchive -archivePath "$SALIDA/TomaAlDia.xcarchive" -exportOptionsPlist "$SALIDA/ExportOptions.plist" \
  -exportPath "$SALIDA/export" -allowProvisioningUpdates
echo "✅ Subida a App Store Connect. Espera a que se procese en TestFlight (10–30 min)."
