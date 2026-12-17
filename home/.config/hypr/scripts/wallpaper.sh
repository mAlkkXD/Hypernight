#!/usr/bin/env bash
# Aplica el wallpaper guardado en ~/.config/quickshell/wallpaper.json.
# Uso: wallpaper.sh [all|<monitor>|sync]
# Un proceso swaybg por monitor.
# `sync` deja solo los swaybg válidos: inicia los que faltan, corrige rutas y
# limpia los de monitores desconectados (reconexiones en caliente).
set -u

STATE="$HOME/.config/quickshell/wallpaper.json"
DEFAULT="$HOME/.config/hypr/wallpapers/default.jpg"
TARGET="${1:-all}"
[ "$TARGET" = "restore" ] && TARGET="all"

# Serializa invocaciones: el hook de monitor y el arranque pueden coincidir.
LOCK="${XDG_RUNTIME_DIR:-/tmp}/hypr-wallpaper.lock"
exec 9>"$LOCK"
flock 9

if [ "$TARGET" = "sync" ]; then
    python3 - "$STATE" "$DEFAULT" <<'PY'
import json, os, signal, subprocess, sys

state_path, default = sys.argv[1], sys.argv[2]

try:
    with open(state_path) as f:
        state = json.load(f)
except Exception:
    state = {}

monitors = []
try:
    out = subprocess.run(["hyprctl", "-j", "monitors"],
                         capture_output=True, text=True).stdout
    monitors = [m["name"] for m in json.loads(out) if not m.get("disabled")]
except Exception:
    pass

# Capas "wallpaper" vivas: si un swaybg quedó colgado sin capa (p. ej. tras
# reconectar la salida con el mismo nombre), hay que reiniciarlo.
layers_ok = False
layer_monitors = set()
try:
    lout = subprocess.run(["hyprctl", "layers", "-j"],
                          capture_output=True, text=True).stdout
    ldata = json.loads(lout)
    if isinstance(ldata, dict):
        layers_ok = True
        for mon, info in ldata.items():
            levels = (info or {}).get("levels") or {}
            for arr in levels.values():
                for layer in arr or []:
                    if (layer or {}).get("namespace") == "wallpaper":
                        layer_monitors.add(mon)
except Exception:
    pass

if not monitors:
    monitors = ["eDP-1"]

per = state.get("monitors") or {}
fallback = state.get("default") or default
if not os.path.isfile(fallback):
    fallback = default

desired = {}
for mon in monitors:
    path = per.get(mon) or fallback
    if not path or not os.path.isfile(path):
        path = fallback
    desired[mon] = path

try:
    uptime = float(open("/proc/uptime").read().split()[0])
except Exception:
    uptime = 0.0
clk = os.sysconf("SC_CLK_TCK")

def proc_age(pid):
    try:
        raw = open("/proc/%d/stat" % pid).read()
        start = int(raw.rsplit(")", 1)[1].split()[19]) / clk
        return max(0.0, uptime - start)
    except Exception:
        return 999.0

def swaybg_procs():
    for pid in os.listdir("/proc"):
        if not pid.isdigit():
            continue
        try:
            raw = open("/proc/" + pid + "/cmdline", "rb").read()
        except Exception:
            continue
        if not raw:
            continue
        args = [a.decode("utf-8", "replace") for a in raw.rstrip(b"\0").split(b"\0")]
        if not args or os.path.basename(args[0]) != "swaybg":
            continue
        out_name = None
        image = None
        for i, arg in enumerate(args):
            if arg == "-o" and i + 1 < len(args):
                out_name = args[i + 1]
            elif arg == "-i" and i + 1 < len(args):
                image = args[i + 1]
        yield int(pid), out_name, image

alive = {}
for pid, out_name, image in swaybg_procs():
    keep = False
    if out_name in desired and out_name not in alive and image == desired[out_name]:
        # Recién lanzado: su capa puede tardar en aparecer.
        if proc_age(pid) < 3.0 or not layers_ok or out_name in layer_monitors:
            keep = True
    if keep:
        alive[out_name] = pid
    else:
        try:
            os.kill(pid, signal.SIGTERM)
        except Exception:
            pass

for mon, path in desired.items():
    if mon in alive:
        continue
    subprocess.Popen(["swaybg", "-o", mon, "-i", path, "-m", "fill"],
                     stdin=subprocess.DEVNULL,
                     stdout=subprocess.DEVNULL,
                     stderr=subprocess.DEVNULL,
                     start_new_session=True)
PY
    exit 0
fi

mapfile -t entries < <(python3 - "$STATE" "$DEFAULT" "$TARGET" <<'PY'
import json, os, subprocess, sys

state_path, default, target = sys.argv[1], sys.argv[2], sys.argv[3]

try:
    state = json.load(open(state_path))
except Exception:
    state = {}

monitors = []
try:
    out = subprocess.run(["hyprctl", "-j", "monitors"],
                         capture_output=True, text=True).stdout
    monitors = [m["name"] for m in json.loads(out) if not m.get("disabled")]
except Exception:
    pass

if not monitors:
    monitors = ["eDP-1"]

if target != "all":
    monitors = [m for m in monitors if m == target] or [target]

per = state.get("monitors") or {}
fallback = state.get("default") or default
if not os.path.isfile(fallback):
    fallback = default

for mon in monitors:
    path = per.get(mon) or fallback
    if not path or not os.path.isfile(path):
        path = fallback
    print(f"{mon}\t{path}")
PY
)

if [ "$TARGET" = "all" ]; then
    pkill -x swaybg 2>/dev/null
else
    pkill -f "swaybg -o $TARGET " 2>/dev/null
fi
sleep 0.2

for entry in "${entries[@]}"; do
    [ -n "$entry" ] || continue
    mon="${entry%%$'\t'*}"
    path="${entry#*$'\t'}"
    # Cerrar el fd del lock en el hijo: si lo hereda, retiene el flock mientras
    # swaybg siga vivo y bloquea todos los cambios posteriores.
    swaybg -o "$mon" -i "$path" -m fill >/dev/null 2>&1 9>&- &
done

exit 0
