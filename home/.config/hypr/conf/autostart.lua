-- Procesos que arrancan con la sesión de Hyprland.

hl.on("hyprland.start", function()
    -- Shell y notificaciones según el perfil activo (hypernight | hyperlight)
    hl.exec_cmd("~/.local/bin/hypr-profile start-session")

    -- Idle
    hl.exec_cmd("pgrep -x hypridle >/dev/null || hypridle")

    -- Portapapeles
    hl.exec_cmd("~/.config/hypr/scripts/clipboard-watch.sh")

    -- Fondo (restaura el elegido en Quickshell, o el default)
    hl.exec_cmd("~/.config/hypr/scripts/wallpaper.sh restore")

    -- Perfil de energía: cada sesión arranca en Equilibrado
    hl.exec_cmd("~/.local/bin/power-mode balanced")
end)
