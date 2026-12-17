-- Procesos que arrancan con la sesión de Hyprland.

hl.on("hyprland.start", function()
    -- Shell y notificaciones según el perfil activo (hypernight | hyperlight)
    hl.exec_cmd("~/.local/bin/hypr-profile start-session")

    -- Idle
    hl.exec_cmd("pgrep -x hypridle >/dev/null || hypridle")

    -- Portapapeles
    hl.exec_cmd("~/.config/hypr/scripts/clipboard-watch.sh")

    -- Fondo (restaura el elegido en Quickshell, o el default)
    hl.exec_cmd("~/.config/hypr/scripts/wallpaper.sh sync")

    -- Perfil de energía: cada sesión arranca en Equilibrado
    hl.exec_cmd("~/.local/bin/power-mode balanced")
end)

-- Fondos al conectar o desconectar monitores: restaura el wallpaper guardado
-- de cada salida y limpia el swaybg de la que se fue.
hl.on("monitor.added", function()
    hl.exec_cmd("sh -c 'sleep 0.6; exec ~/.config/hypr/scripts/wallpaper.sh sync'")
end)

hl.on("monitor.removed", function()
    hl.exec_cmd("~/.config/hypr/scripts/wallpaper.sh sync")
end)
