#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE="$ROOT/export_presets.example.cfg"
LOCAL="$ROOT/export_presets.cfg"
if [[ -e "$LOCAL" ]]; then
  echo "Keeping existing local export config: $LOCAL"
else
  install -m 600 "$TEMPLATE" "$LOCAL"
  echo "Created private local Android export config (mode 600)."
fi
echo "Open Project > Export in Godot and configure release keystore values locally."
echo "Never commit export_presets.cfg or signing credentials."
