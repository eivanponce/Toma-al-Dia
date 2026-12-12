#!/usr/bin/env bash
# Captura la pantalla principal (datos de ejemplo) en todos los idiomas admitidos y monta una rejilla.
# Spec 004, RNF-2. Uso: ./scripts/capturas-idiomas.sh [carpeta_salida]   (por defecto, /tmp/capturas-idiomas)
set -euo pipefail
cd "$(dirname "$0")/.."
SALIDA="${1:-/tmp/capturas-idiomas}"; mkdir -p "$SALIDA"
SIMULADOR="${SIMULADOR:-iPhone 17}"
DD="$SALIDA/DerivedData"
IDIOMAS="es:es_ES en:en_US pt-BR:pt_BR fr:fr_FR de:de_DE it:it_IT ca:ca_ES zh-Hans:zh_CN zh-Hant:zh_TW ja:ja_JP ko:ko_KR
uk:uk_UA ru:ru_RU pl:pl_PL cs:cs_CZ sk:sk_SK hr:hr_HR ro:ro_RO nl:nl_NL sv:sv_SE da:da_DK nb:nb_NO fi:fi_FI el:el_GR
hu:hu_HU tr:tr_TR hi:hi_IN id:id_ID ms:ms_MY th:th_TH vi:vi_VN"

xcrun simctl bootstatus "$SIMULADOR" -b >/dev/null
xcodegen generate --quiet
xcodebuild -project TomaAlDia.xcodeproj -scheme TomaAlDia -destination "platform=iOS Simulator,name=$SIMULADOR" \
  -derivedDataPath "$DD" -quiet build
xcrun simctl install "$SIMULADOR" "$DD/Build/Products/Debug-iphonesimulator/TomaAlDia.app"
xcrun simctl status_bar "$SIMULADOR" override --time "9:41" >/dev/null 2>&1 || true

capturas=()
for par in $IDIOMAS; do
  idioma="${par%%:*}"; region="${par##*:}"
  xcrun simctl terminate "$SIMULADOR" com.eivanponce.TomaAlDia >/dev/null 2>&1 || true
  xcrun simctl launch "$SIMULADOR" com.eivanponce.TomaAlDia -datosDeEjemplo -AppleLanguages "($idioma)" -AppleLocale "$region" >/dev/null
  sleep 3
  xcrun simctl io "$SIMULADOR" screenshot "$SALIDA/$idioma.png" >/dev/null 2>&1
  sips -Z 640 "$SALIDA/$idioma.png" --out "$SALIDA/$idioma.png" >/dev/null
  capturas+=("$SALIDA/$idioma.png")
  echo "· $idioma"
done
xcrun simctl status_bar "$SIMULADOR" clear >/dev/null 2>&1 || true
swift scripts/rejilla-de-imagenes.swift 8 "$SALIDA/rejilla.png" "${capturas[@]}"
echo "Rejilla: $SALIDA/rejilla.png"
