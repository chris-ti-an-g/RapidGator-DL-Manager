#!/bin/bash
# WebDL – macOS starter
# Doppelklick im Finder oder im Terminal: ./run-mac.command
set -e
cd "$(dirname "$0")"

if ! command -v node >/dev/null 2>&1; then
  echo "Node.js fehlt. Installiere es von https://nodejs.org/ oder mit: brew install node"
  open "https://nodejs.org/en/download" 2>/dev/null || true
  exit 1
fi

if [ ! -d node_modules ]; then
  echo "Installiere Abhängigkeiten (einmalig)..."
  npm install
fi

# Electron lädt sein Binary beim Install; falls das fehlgeschlagen ist, nachholen.
if [ ! -d "node_modules/electron/dist" ]; then
  echo "Lade Electron-Runtime nach..."
  node node_modules/electron/install.js
fi

exec npm start
