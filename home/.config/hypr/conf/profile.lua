-- Perfil activo de Hyprland.
-- Lo escribe ~/.local/bin/hypr-profile. Si no existe el archivo, se usa el
-- perfil "hypernight", que es el ricing de siempre.

local id = "hypernight"
local home = os.getenv("HOME") or ""
local file = io.open(home .. "/.config/hypr/.profile", "r")

if file then
    local value = file:read("*l")
    file:close()
    if value == "hyperlight" then
        id = "hyperlight"
    end
end

Profile = {
    id = id,
}
