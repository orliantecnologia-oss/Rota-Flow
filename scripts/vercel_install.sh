#!/usr/bin/env bash
set -euo pipefail

FLUTTER_DIR="${FLUTTER_DIR:-/tmp/flutter-sdk}"
export PUB_CACHE="${PUB_CACHE:-/tmp/.pub-cache}"

if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
  echo "[vercel_install] Installing Flutter stable SDK into $FLUTTER_DIR..."
  rm -rf "$FLUTTER_DIR"
  git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi

git config --global --add safe.directory "$FLUTTER_DIR" || true
export PATH="$FLUTTER_DIR/bin:$PATH"

flutter --version
flutter config --no-analytics --enable-web
flutter precache --web

cd 01_APLICATIVO_CLIENTE
flutter pub get
