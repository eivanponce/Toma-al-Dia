#!/usr/bin/env bash
# Convierte un audio del autor al CAF que usa la app (spec 002, RNF-4).
# Uso: ./scripts/convertir-audio.sh origen.(wav|aiff|mp3|m4a) aviso|alarma
set -euo pipefail
cd "$(dirname "$0")/.."
ORIGEN="${1:?Uso: ./scripts/convertir-audio.sh origen aviso|alarma}"
case "${2:-}" in
  aviso|alarma) DESTINO="sonidos/toma_$2.caf" ;;
  *) echo "El segundo argumento debe ser 'aviso' (notificaciones) o 'alarma' (alarmas)."; exit 1 ;;
esac

afconvert -f caff -d LEI16@44100 -c 1 "$ORIGEN" "$DESTINO"
echo "Creado $DESTINO"
./scripts/comprobar-recursos.sh
