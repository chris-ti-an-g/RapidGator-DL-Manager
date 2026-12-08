#!/bin/bash
# WebDL – macOS starter WITHOUT Node.js / npm installed.
#
# The prebuilt Electron.app already contains the Node runtime, so we only
# download that release zip and run it against this folder.
#
# Usage:  ./run-mac-nonode.command   (or double-click it in Finder)
set -euo pipefail
cd "$(dirname "$0")"

APP_DIR="$PWD"
CACHE_DIR=".electron-cache"
ELECTRON_DIR=".electron"

# --- figure out which Electron build to fetch -------------------------------
case "$(uname -m)" in
  arm64)  ARTIFACT_ARCH="darwin-arm64" ;;
  x86_64) ARTIFACT_ARCH="darwin-x64" ;;
  *)
    echo "Unbekannte CPU-Architektur: $(uname -m)" >&2
    exit 1
    ;;
esac

# Exact version from package-lock.json, fallback to package.json range.
VERSION="$(grep -A4 '"node_modules/electron":' package-lock.json 2>/dev/null \
  | sed -n 's/^[[:space:]]*"version": "\([^"]*\)".*/\1/p' | head -1)"
if [ -z "$VERSION" ]; then
  VERSION="$(sed -n 's/.*"electron": *"\^*\([0-9][^"]*\)".*/\1/p' package.json | head -1)"
fi
if [ -z "$VERSION" ]; then
  echo "Konnte die Electron-Version nicht ermitteln (package.json)." >&2
  exit 1
fi

ZIP_NAME="electron-v${VERSION}-${ARTIFACT_ARCH}.zip"
URL="https://github.com/electron/electron/releases/download/v${VERSION}/${ZIP_NAME}"

# --- download + unpack once ------------------------------------------------
if [ ! -x "${ELECTRON_DIR}/Electron.app/Contents/MacOS/Electron" ]; then
  mkdir -p "$CACHE_DIR"
  if [ ! -f "${CACHE_DIR}/${ZIP_NAME}" ]; then
    echo "Lade Electron ${VERSION} (${ARTIFACT_ARCH}, ~100 MB)..."
    curl -fL --progress-bar "$URL" -o "${CACHE_DIR}/${ZIP_NAME}.part"
    mv "${CACHE_DIR}/${ZIP_NAME}.part" "${CACHE_DIR}/${ZIP_NAME}"
  fi
  echo "Entpacke..."
  rm -rf "$ELECTRON_DIR"
  mkdir -p "$ELECTRON_DIR"
  unzip -q -o "${CACHE_DIR}/${ZIP_NAME}" -d "$ELECTRON_DIR"
  # Downloads get a quarantine flag; without removing it macOS refuses to start.
  xattr -dr com.apple.quarantine "$ELECTRON_DIR" 2>/dev/null || true
fi

echo "Starte WebDL..."
exec "${ELECTRON_DIR}/Electron.app/Contents/MacOS/Electron" "$APP_DIR" "$@"
