#!/usr/bin/env bash
# Comprueba la versión final (Release) que se sube a la App Store (spec 006, RF-1 a RF-4):
# sin nada de desarrollo, con manifiesto de privacidad, declaración de cifrado y versión 1.0.
set -euo pipefail
cd "$(dirname "$0")/.."
DD="${TMPDIR:-/tmp}/tomaaldia-release"
xcodebuild -project TomaAlDia.xcodeproj -scheme TomaAlDia -configuration Release \
  -destination "generic/platform=iOS Simulator" -derivedDataPath "$DD" -quiet \
  CODE_SIGNING_ALLOWED=NO build
APP="$DD/Build/Products/Release-iphonesimulator/TomaAlDia.app"
fallos=0
# Se buscan los tipos de desarrollo (su nombre queda en los metadatos del binario). Los argumentos cortos como
# "-datosDeEjemplo" no sirven: Swift guarda las cadenas de ≤ 15 bytes incrustadas en el código, no como texto.
for marca in "DatosDeEjemplo" "ModoCaptura" "capturaFormulario" "capturaPropinas"; do
  if grep -rqa -- "$marca" "$APP"; then echo "❌ La versión final contiene «${marca}» (solo debe existir en desarrollo)"; fallos=1; fi
done
[[ -f "$APP/PrivacyInfo.xcprivacy" ]] || { echo "❌ Falta PrivacyInfo.xcprivacy en la app"; fallos=1; }
cifrado=$(/usr/libexec/PlistBuddy -c "Print :ITSAppUsesNonExemptEncryption" "$APP/Info.plist" 2>/dev/null || echo "falta")
[[ "$cifrado" == "false" ]] || { echo "❌ ITSAppUsesNonExemptEncryption debe ser NO (es: $cifrado)"; fallos=1; }
version=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$APP/Info.plist")
[[ "$version" == "1.0" ]] || { echo "❌ La versión debe ser 1.0 (es: $version)"; fallos=1; }
if (( fallos == 0 )); then echo "✅ Versión final $version ($(/usr/libexec/PlistBuddy -c "Print :CFBundleVersion" "$APP/Info.plist")) limpia, con privacidad y cifrado declarados"; fi
exit $fallos
