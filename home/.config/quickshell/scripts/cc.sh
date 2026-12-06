#!/usr/bin/env bash
# cc.sh: manda un comando IPC al shell del perfil activo.
#   cc.sh toggle | open | close | wallpaper | ...
set -u

profile=$(head -n 1 "$HOME/.config/hypr/.profile" 2>/dev/null || echo hypernight)

if [ "$profile" = "hyperlight" ]; then
    exec quickshell ipc -p "$HOME/.config/quickshell/hyperlight" call cc "$@"
fi

exec quickshell ipc call cc "$@"
