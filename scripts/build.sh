#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

ROJO_VERSION="7.4.4"
ROJO_BIN="${ROJO_BIN:-./.tools/rojo}"

install_rojo() {
  if command -v rojo >/dev/null 2>&1; then
    ROJO_BIN="rojo"
    return
  fi
  if [[ -x "$ROJO_BIN" ]]; then
    return
  fi
  echo "→ Installation de Rojo ${ROJO_VERSION}..."
  mkdir -p .tools
  curl -fsSL "https://github.com/rojo-rbx/rojo/releases/download/v${ROJO_VERSION}/rojo-${ROJO_VERSION}-linux-x86_64.zip" -o .tools/rojo.zip
  unzip -o .tools/rojo.zip -d .tools
  chmod +x .tools/rojo
  ROJO_BIN="./.tools/rojo"
}

install_rojo
echo "→ Build SplashAndDash.rbxlx"
"$ROJO_BIN" build default.project.json -o SplashAndDash.rbxlx
echo "✓ Fichier généré: SplashAndDash.rbxlx"
echo "  Ouvrir dans Roblox Studio → File → Open from File"
