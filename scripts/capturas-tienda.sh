#!/usr/bin/env bash
# Capturas de la App Store (spec 006, RF-9): iPhone 17 Pro Max (6,9", 1320 × 2868), 4 por idioma × 31 idiomas.
# Orden: 1 principal oscuro · 2 principal claro · 3 formulario · 4 propinas. Salida: capturas-tienda/<idioma tienda>/.
# Uso: ./scripts/capturas-tienda.sh [idioma…]   (sin argumentos, todos)
set -euo pipefail
cd "$(dirname "$0")/.."
SIMULADOR="${SIMULADOR:-iPhone 17 Pro Max}"
SALIDA="capturas-tienda"; DD="${TMPDIR:-/tmp}/tomaaldia-capturas"
# idioma de la app : región : código de App Store Connect
IDIOMAS="es:es_ES:es-ES en:en_US:en-US pt-BR:pt_BR:pt-BR fr:fr_FR:fr-FR de:de_DE:de-DE it:it_IT:it ca:ca_ES:ca
zh-Hans:zh_CN:zh-Hans zh-Hant:zh_TW:zh-Hant ja:ja_JP:ja ko:ko_KR:ko uk:uk_UA:uk ru:ru_RU:ru pl:pl_PL:pl cs:cs_CZ:cs
sk:sk_SK:sk hr:hr_HR:hr ro:ro_RO:ro nl:nl_NL:nl-NL sv:sv_SE:sv da:da_DK:da nb:nb_NO:no fi:fi_FI:fi el:el_GR:el
hu:hu_HU:hu tr:tr_TR:tr hi:hi_IN:hi id:id_ID:id ms:ms_MY:ms th:th_TH:th vi:vi_VN:vi"
SOLO=" ${*:-} "

xcrun simctl boot "$SIMULADOR" 2>/dev/null || true
xcrun simctl bootstatus "$SIMULADOR" -b >/dev/null
xcodegen generate --quiet
xcodebuild -project TomaAlDia.xcodeproj -scheme TomaAlDia -destination "platform=iOS Simulator,name=$SIMULADOR" \
  -derivedDataPath "$DD" -quiet build
xcrun simctl uninstall "$SIMULADOR" com.eivanponce.TomaAlDia 2>/dev/null || true
xcrun simctl install "$SIMULADOR" "$DD/Build/Products/Debug-iphonesimulator/TomaAlDia.app"
xcrun simctl status_bar "$SIMULADOR" override --time "9:41" --batteryState charged --batteryLevel 100 \
  --wifiBars 3 --cellularMode active --cellularBars 4 >/dev/null 2>&1 || true

captura() { # apariencia archivo argumentos…
  local apariencia="$1" archivo="$2"; shift 2
  xcrun simctl ui "$SIMULADOR" appearance "$apariencia"
  xcrun simctl terminate "$SIMULADOR" com.eivanponce.TomaAlDia >/dev/null 2>&1 || true
  xcrun simctl launch "$SIMULADOR" com.eivanponce.TomaAlDia -datosDeEjemplo -capturaTienda "$@" >/dev/null
  sleep 4
  xcrun simctl io "$SIMULADOR" screenshot "$archivo" >/dev/null 2>&1
}

for trio in $IDIOMAS; do
  idioma="${trio%%:*}"; resto="${trio#*:}"; region="${resto%%:*}"; tienda="${resto##*:}"
  [[ "$SOLO" == "  " || "$SOLO" == *" $idioma "* ]] || continue
  carpeta="$SALIDA/$tienda"; mkdir -p "$carpeta"
  idiomaArg=(-AppleLanguages "($idioma)" -AppleLocale "$region")
  captura dark  "$carpeta/1-principal-oscuro.png" "${idiomaArg[@]}"
  captura light "$carpeta/2-principal-claro.png" "${idiomaArg[@]}"
  captura dark  "$carpeta/3-formulario.png" "${idiomaArg[@]}" -capturaFormulario
  captura dark  "$carpeta/4-propinas.png" "${idiomaArg[@]}" -capturaPropinas
  echo "· $tienda"
done
xcrun simctl ui "$SIMULADOR" appearance dark
xcrun simctl status_bar "$SIMULADOR" clear >/dev/null 2>&1 || true
echo "Capturas en $SALIDA/"
