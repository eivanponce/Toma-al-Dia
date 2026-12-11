#!/usr/bin/env bash
# Genera el icono y el logo de la app a partir del logo del autor (spec 002 RNF-3/RNF-6, spec 003 C3).
# Solo usa herramientas de Apple: Swift + AppKit (scripts/renderizar-svg.swift) y sips para comprobar.
set -euo pipefail
cd "$(dirname "$0")/.."
ORIGEN="${1:-recursos/logo.svg}"
ASSETS="TomaAlDia/Assets.xcassets"

# Icono: 1024 px, cuadrado y sin transparencia (iOS redondea las esquinas).
mkdir -p "$ASSETS/AppIcon.appiconset"
swift scripts/renderizar-svg.swift "$ORIGEN" "$ASSETS/AppIcon.appiconset/AppIcon.png" 1024 --opaco
echo "Creado $ASSETS/AppIcon.appiconset/AppIcon.png"

# Logo de la cabecera: esquinas redondeadas y transparente fuera de la forma.
mkdir -p "$ASSETS/Logo.imageset"
swift scripts/renderizar-svg.swift "$ORIGEN" "$ASSETS/Logo.imageset/Logo.png" 512 --redondeado
cat > "$ASSETS/Logo.imageset/Contents.json" <<'JSON'
{
  "images" : [
    {
      "filename" : "Logo.png",
      "idiom" : "universal"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
JSON
echo "Creado $ASSETS/Logo.imageset/Logo.png"

# Spec 003 (C2): logo de la pantalla de arranque, 160 pt (≈ 40 % del ancho de un iPhone), en @2x y @3x.
mkdir -p "$ASSETS/LogoArranque.imageset"
swift scripts/renderizar-svg.swift "$ORIGEN" "$ASSETS/LogoArranque.imageset/LogoArranque@2x.png" 320 --redondeado
swift scripts/renderizar-svg.swift "$ORIGEN" "$ASSETS/LogoArranque.imageset/LogoArranque@3x.png" 480 --redondeado
cat > "$ASSETS/LogoArranque.imageset/Contents.json" <<'JSON'
{
  "images" : [
    { "idiom" : "universal", "scale" : "1x" },
    { "filename" : "LogoArranque@2x.png", "idiom" : "universal", "scale" : "2x" },
    { "filename" : "LogoArranque@3x.png", "idiom" : "universal", "scale" : "3x" }
  ],
  "info" : { "author" : "xcode", "version" : 1 }
}
JSON
echo "Creado $ASSETS/LogoArranque.imageset"
