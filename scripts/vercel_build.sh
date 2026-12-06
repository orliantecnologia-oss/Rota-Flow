#!/usr/bin/env bash
set -euo pipefail

FLUTTER_DIR="${FLUTTER_DIR:-/tmp/flutter-sdk}"
export PUB_CACHE="${PUB_CACHE:-/tmp/.pub-cache}"

if [ ! -x "$FLUTTER_DIR/bin/flutter" ] && ! command -v flutter >/dev/null 2>&1; then
  echo "[vercel_build] Flutter SDK not found; cloning stable..."
  rm -rf "$FLUTTER_DIR"
  git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi

if [ -d "$FLUTTER_DIR/bin" ]; then
  git config --global --add safe.directory "$FLUTTER_DIR" || true
  export PATH="$FLUTTER_DIR/bin:$PATH"
fi

cd 01_APLICATIVO_CLIENTE
flutter pub get
flutter gen-l10n
flutter build web --release \
  --dart-define="APP_ENV=${APP_ENV:-production}" \
  --dart-define="SUPABASE_URL=${SUPABASE_URL:-}" \
  --dart-define="SUPABASE_ANON_KEY=${SUPABASE_ANON_KEY:-}" \
  --dart-define="TENANT_SLUG=${TENANT_SLUG:-rotaflow-express}"
