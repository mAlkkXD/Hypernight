#!/usr/bin/env bash
# wallpaper-set.sh <monitor> <ruta>
# Actualiza wallpaper.json para un monitor y aplica swaybg.
set -u

STATE="$HOME/.config/quickshell/wallpaper.json"
MON="${1:-}"
SRC="${2:-}"

[ -n "$MON" ] && [ -f "$SRC" ] || exit 2

python3 - "$STATE" "$MON" "$SRC" <<'PY'
import json, os, sys, tempfile

state_path, monitor, src = sys.argv[1], sys.argv[2], sys.argv[3]

try:
    with open(state_path) as f:
        state = json.load(f)
except Exception:
    state = {}

state.setdefault("mode", "per-monitor")
state.setdefault("default", src)
state.setdefault("monitors", {})[monitor] = src

os.makedirs(os.path.dirname(state_path), exist_ok=True)
fd, tmp = tempfile.mkstemp(dir=os.path.dirname(state_path))
with os.fdopen(fd, "w") as f:
    json.dump(state, f, indent=4)
    f.write("\n")
os.replace(tmp, state_path)
PY

pkill -f "swaybg -o $MON " 2>/dev/null || true
sleep 0.15
(setsid swaybg -o "$MON" -i "$SRC" -m fill >/dev/null 2>&1 &)
