-- Perfil Hyperlight: oscuro, superficies sólidas, radios grandes, sombra amplia
-- y sin aura. La paleta y el acento siguen viniendo de colors.lua y del
-- Control Center; este archivo solo cambia la estructura visual.

hl.config({
    general = {
        gaps_in     = 6,
        gaps_out    = 16,
        border_size = 1,
        col = {
            inactive_border = "rgba(3a344688)",
        },
        snap = {
            enabled        = true,
            window_gap     = 10,
            monitor_gap    = 12,
            border_overlap = false,
            respect_gaps   = true,
        },
    },

    decoration = {
        rounding       = 24,
        rounding_power = 2,

        active_opacity     = 1.0,
        inactive_opacity   = 0.97,
        fullscreen_opacity = 1.0,

        blur = {
            enabled           = true,
            size              = 10,
            passes            = 3,
            vibrancy          = 0.10,
            vibrancy_darkness = 0.08,
            noise             = 0.008,
            contrast          = 1.0,
            brightness        = 0.95,
            ignore_opacity    = true,
            new_optimizations = true,
            popups            = true,
            xray              = true,
        },

        shadow = {
            enabled      = true,
            range        = 28,
            render_power = 3,
            sharp        = false,
            color        = "rgba(00000066)",
            offset       = { 0, 8 },
        },

        -- Hyperlight no lleva aura; la profundidad la da la sombra.
        glow = {
            enabled = false,
        },

        dim_inactive = true,
        dim_strength = 0.08,
        dim_special  = 0.30,
    },

    animations = {
        enabled              = true,
        workspace_wraparound = true,
    },

    dwindle = {
        preserve_split = true,
        force_split    = 0,
        smart_split    = false,
    },

    misc = {
        font_family = "Google Sans Flex",
    },
})

--------------------------------------------------------------------------------
-- Curvas y animaciones Hyperlight: resortes suaves, entradas amplias.
--------------------------------------------------------------------------------

hl.curve("hosOut",    { type = "bezier", points = { {0.22, 1},    {0.36, 1}    } })
hl.curve("hosIn",     { type = "bezier", points = { {0.64, 0},    {0.78, 0}    } })
hl.curve("hosSmooth", { type = "bezier", points = { {0.4, 0},     {0.2, 1}     } })
hl.curve("hosSnap",   { type = "bezier", points = { {0.2, 0},     {0, 1}       } })
hl.curve("hosSpring", { type = "spring", mass = 1, stiffness = 170, dampening = 24 })

hl.animation({ leaf = "global",        enabled = true, speed = 7,   bezier = "hosSmooth" })
hl.animation({ leaf = "border",        enabled = true, speed = 6,   bezier = "hosOut" })
hl.animation({ leaf = "windows",       enabled = true, speed = 6,   spring = "hosSpring" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 6.2, spring = "hosSpring", style = "popin 96%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 3.2, bezier = "hosIn",     style = "popin 88%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 3.4, bezier = "hosOut" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 2.6, bezier = "hosIn" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.4, bezier = "hosSmooth" })
hl.animation({ leaf = "layers",        enabled = true, speed = 4.4, bezier = "hosOut" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 5.2, spring = "hosSpring", style = "popin 97%" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 3,   bezier = "hosIn",     style = "popin 92%" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 2.6, bezier = "hosSmooth" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 2,   bezier = "hosSmooth" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 3.8, bezier = "hosOut",    style = "slide" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 3.4, bezier = "hosOut",    style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 2.8, bezier = "hosSmooth", style = "slide" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,   bezier = "hosSnap" })
