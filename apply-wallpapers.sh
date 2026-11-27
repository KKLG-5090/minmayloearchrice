#!/bin/sh
set -eu

original_mode=$(python3 - <<'PY'
import json
from pathlib import Path
session = json.loads((Path.home() / '.local/state/dms/session.json').read_text())
print('light' if session.get('isLightMode', True) else 'dark')
PY
)

restore_mode() {
    dms ipc call theme "$original_mode" >/dev/null 2>&1 || true
}
trap restore_mode EXIT

dms ipc call theme light
sleep 1
dms ipc call wallpaper set "$HOME/Downloads/tifa-glacier-light.jpg"
dms ipc call theme dark
sleep 1
dms ipc call wallpaper set "$HOME/Downloads/tifa-glacier-dark.jpg"
dms ipc call theme "$original_mode"
trap - EXIT

echo "Applied Glacier wallpapers for light and dark mode."
