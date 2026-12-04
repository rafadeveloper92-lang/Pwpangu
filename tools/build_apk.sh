#!/usr/bin/env bash
# Build a debug APK with Godot 4.3 headless export.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

GODOT_BIN="${GODOT_BIN:-$HOME/bin/godot}"
if [[ ! -x "$GODOT_BIN" ]]; then
  if command -v godot >/dev/null 2>&1; then
    GODOT_BIN="$(command -v godot)"
  else
    echo "Godot not found. Set GODOT_BIN or install Godot 4.3."
    exit 1
  fi
fi

SDK_ROOT="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
if [[ ! -d "$SDK_ROOT" ]]; then
  echo "Android SDK not found at $SDK_ROOT"
  echo "Install Android SDK and set ANDROID_HOME."
  exit 1
fi

JAVA_HOME_PATH="${JAVA_HOME:-}"
if [[ -z "$JAVA_HOME_PATH" ]] && command -v java >/dev/null 2>&1; then
  JAVA_HOME_PATH="$(dirname "$(dirname "$(readlink -f "$(command -v java)")")")"
fi
if [[ -z "$JAVA_HOME_PATH" || ! -d "$JAVA_HOME_PATH" ]]; then
  echo "Java SDK not found. Install JDK 17+ and/or set JAVA_HOME."
  exit 1
fi

mkdir -p "$HOME/.config/godot"
EDITOR_SETTINGS="$HOME/.config/godot/editor_settings-4.3.tres"
cat > "$EDITOR_SETTINGS" <<EOF
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/android_sdk_path = "$SDK_ROOT"
export/android/java_sdk_path = "$JAVA_HOME_PATH"
export/android/debug_keystore = "$ROOT/android/debug.keystore"
export/android/debug_keystore_user = "androiddebugkey"
export/android/debug_keystore_pass = "android"
EOF

mkdir -p "$ROOT/build"
OUT="$ROOT/build/pangu-debug.apk"

echo "==> Importing project..."
"$GODOT_BIN" --headless --path "$ROOT" --import || true

echo "==> Exporting Android debug APK -> $OUT"
"$GODOT_BIN" --headless --path "$ROOT" --export-debug "Android" "$OUT"

if [[ -f "$OUT" ]]; then
  ls -lh "$OUT"
  echo "APK ready: $OUT"
else
  echo "Export failed (APK missing)."
  exit 1
fi
