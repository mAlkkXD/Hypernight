-- Perfil activo de Hyprland.
-- Lo escribe ~/.local/bin/hypr-profile. Si no existe el archivo, se usa el
-- perfil "current", que es el ricing de siempre.

local id = "current"
local home = os.getenv("HOME") or ""
local file = io.open(home .. "/.config/hypr/.profile", "r")

if file then
    local value = file:read("*l")
    file:close()
    if value == "hyperos" then
        id = "hyperos"
    end
end

Profile = {
    id = id,
}
