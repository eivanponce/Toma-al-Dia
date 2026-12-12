#!/usr/bin/env bash
# Comando de verificación del proyecto (AGENTS.md). Debe terminar en verde antes de cerrar una tarea.
set -euo pipefail
cd "$(dirname "$0")/.."

SIMULADOR="${SIMULADOR:-iPhone 17}"
DESTINO="platform=iOS Simulator,name=$SIMULADOR,OS=26.5"

echo "▶ 1/7 Tests del motor de pautas (swift test)"
swift test --package-path MotorDePautas

echo "▶ 2/7 Textos en el catálogo (principio 6)"
swift scripts/comprobar-textos.swift

echo "▶ 3/7 Sonidos e icono (spec 002)"
./scripts/comprobar-recursos.sh

echo "▶ 4/7 Generando TomaAlDia.xcodeproj (xcodegen)"
xcodegen generate --quiet

echo "▶ 5/7 Compilando y testeando la app ($DESTINO)"
# Arranca el simulador y espera a que esté listo (evita el error "Busy / preflight checks").
xcrun simctl bootstatus "$SIMULADOR" -b >/dev/null
xcodebuild -project TomaAlDia.xcodeproj -scheme TomaAlDia \
  -destination "$DESTINO" -quiet build test

echo "▶ 6/7 Versión final (spec 006)"
./scripts/comprobar-version-final.sh

echo "▶ 7/7 Ficha de la App Store (spec 006)"
swift scripts/comprobar-ficha.swift

echo "✅ Verificación correcta"
