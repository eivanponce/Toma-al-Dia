#!/usr/bin/env bash
# Comprueba los sonidos y el icono que usa la app (spec 002, RNF-2 y RNF-3).
# SONIDOS_DIR permite comprobar otra carpeta (útil para probar el propio script).
set -euo pipefail
cd "$(dirname "$0")/.."
SONIDOS_DIR="${SONIDOS_DIR:-sonidos}"
ICONO="TomaAlDia/Assets.xcassets/AppIcon.appiconset/AppIcon.png"
fallos=0

for nombre in toma_aviso toma_alarma; do
  archivo="$SONIDOS_DIR/$nombre.caf"
  if [[ ! -f "$archivo" ]]; then
    echo "❌ Falta $archivo"; fallos=1; continue
  fi
  tipo=$(afinfo "$archivo" 2>/dev/null | awk -F': *' '/File type ID/ {print $2}')
  duracion=$(afinfo "$archivo" 2>/dev/null | awk '/estimated duration/ {print $3}')
  if [[ "$tipo" != "caff" ]]; then
    echo "❌ $archivo no es un CAF (tipo: ${tipo:-desconocido})"; fallos=1; continue
  fi
  if ! awk -v d="${duracion:-0}" 'BEGIN { exit !(d > 0 && d <= 30) }'; then
    echo "❌ $archivo dura ${duracion:-?} s (máximo 30 s)"; fallos=1; continue
  fi
  echo "✅ $archivo (${duracion} s)"
done

if [[ ! -f "$ICONO" ]]; then
  echo "❌ Falta $ICONO (ejecuta ./scripts/generar-icono.sh)"; fallos=1
else
  ancho=$(sips -g pixelWidth "$ICONO" | awk '/pixelWidth/ {print $2}')
  alto=$(sips -g pixelHeight "$ICONO" | awk '/pixelHeight/ {print $2}')
  alfa=$(sips -g hasAlpha "$ICONO" | awk '/hasAlpha/ {print $2}')
  if [[ "$ancho" != 1024 || "$alto" != 1024 || "$alfa" != "no" ]]; then
    echo "❌ $ICONO debe medir 1024 × 1024 y no tener transparencia (mide ${ancho} × ${alto}, alfa: ${alfa})"; fallos=1
  elif (( $(swift scripts/colores-de-imagen.swift "$ICONO") < 3 )); then
    echo "❌ $ICONO parece vacío (casi un solo color): revisa ./scripts/generar-icono.sh"; fallos=1
  else
    echo "✅ $ICONO (1024 × 1024, sin transparencia, con contenido)"
  fi
fi

exit $fallos
