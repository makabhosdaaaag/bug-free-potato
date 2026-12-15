#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODE="${1:-all}"
GODOT_BIN="${GODOT_BIN:-$(command -v godot || command -v godot4 || true)}"
if [[ -z "$GODOT_BIN" ]]; then
  echo "ERROR: Godot 4 executable not found. Set GODOT_BIN to a Godot 4.3+ binary." >&2
  exit 2
fi
if [[ ! -f "$ROOT/export_presets.cfg" ]]; then
  "$ROOT/scripts/setup_android_export.sh"
fi
mkdir -p "$ROOT/build/android"
export_one() {
  local flag="$1" preset="$2" artifact="$3"
  echo "Exporting $preset -> $artifact"
  "$GODOT_BIN" --headless --path "$ROOT" "$flag" "$preset" "$ROOT/$artifact"
  if [[ ! -s "$ROOT/$artifact" ]]; then
    echo "ERROR: Export command completed without producing $artifact" >&2
    exit 3
  fi
  echo "Created $(du -h "$ROOT/$artifact" | cut -f1) $artifact"
}
case "$MODE" in
  debug)
    export_one --export-debug "Android Debug APK" "build/android/NeonRonin-debug.apk"
    ;;
  release)
    export_one --export-release "Android Release APK" "build/android/NeonRonin-release.apk"
    export_one --export-release "Android Play AAB" "build/android/NeonRonin-release.aab"
    ;;
  all)
    export_one --export-debug "Android Debug APK" "build/android/NeonRonin-debug.apk"
    export_one --export-release "Android Release APK" "build/android/NeonRonin-release.apk"
    export_one --export-release "Android Play AAB" "build/android/NeonRonin-release.aab"
    ;;
  *)
    echo "Usage: $0 [debug|release|all]" >&2
    exit 64
    ;;
esac
