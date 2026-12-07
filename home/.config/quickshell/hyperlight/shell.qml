// Hyperlight shell — perfil alternativo de Hypernight.
// Comparte paleta, acento automático y wallpaper con el shell Hypernight.
// Estructura: píldora superior, dock, widgets de escritorio y centro de control.

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.SystemTray
import Quickshell.Bluetooth
import Quickshell.Services.Mpris

ShellRoot {
    id: root

    readonly property string home: Quickshell.env("HOME") || "/home/malkkxd"
    readonly property string uiFont: "Google Sans Flex"
    readonly property string iconFont: "JetBrainsMono Nerd Font"

    property var theme: ({
        bg: "#130c11",
        bgAlt: "#21191e",
        surface: "#251d22",
        surfaceHigh: "#30282d",
        text: "#eedfe5",
        subtext: "#d6c1cc",
        outline: "#9e8c96",
        accent: "#c4e1e9",
        accentSoft: "#d6eaf0",
        accentDim: "#c4e1e933",
        mauve: "#cba6f7",
        red: "#f38ba8",
        yellow: "#f9e2af",
        green: "#a6e3a1",
        blue: "#89b4fa"
    })

    property string uiLanguage: "es"
    property bool uiLanguageInitialized: false

    property real cpuUsage: 0
    property real memUsage: 0
    property int gpuUsage: 0
    property var prevCpu: ({ total: 0, idle: 0 })

    property int batteryLevel: 0
    property string batteryStatus: ""

    property int volumePercent: 0
    property bool volumeMuted: false
    property int micVolume: 0
    property bool micMuted: false
    property int brightness: 50

    property bool wifiOn: false
    property string wifiSsid: ""
    property bool btOn: false

    property bool dnd: false
    property bool keepAwake: false
    property bool nightLightOn: false
    property int nightLightTemp: 4200
    property bool nightLightInitialized: false

    property string profile: "hypernight"
    property bool dockRevealed: true
    property bool dockHovered: false
    readonly property int dockHideDelay: 4000
    property var fullscreenMonitors: ({})
    property bool ccOpen: false
    property string ccMonitor: ""
    property bool wpOpen: false
    property string wpMonitor: ""
    property var wallpapers: []
    property int tick: 0

    property string accentMode: "auto"
    property bool accentInitialized: false
    property int keyboardLayoutIndex: 0

    readonly property var btAdapter: Bluetooth.defaultAdapter

    readonly property var mediaPlayer: {
        root.tick
        const list = Mpris.players.values
        if (list.length === 0)
            return null
        return list.find(p => p.isPlaying) || list[0]
    }

    // Mientras haya un Short de YouTube cargado en cualquier reproductor
    // MPRIS (Firefox lo expone en xesam:url), el dock mantiene su zona
    // reservada aunque esté oculto. Así el viewport no cambia al mostrar u
    // ocultar el dock y YouTube Shorts no salta de vídeo al redimensionar.
    readonly property bool shortLoaded: {
        root.tick
        const list = Mpris.players.values
        for (const p of list) {
            const md = p.metadata
            if (!md)
                continue
            const u = md["xesam:url"]
            if (typeof u === "string"
                    && u.indexOf("youtube.com") !== -1
                    && u.indexOf("/shorts/") !== -1)
                return true
        }
        return false
    }

    readonly property real mediaProgress: {
        root.tick
        const p = root.mediaPlayer
        if (!p || !p.length || p.length <= 0)
            return 0
        return Math.max(0, Math.min(1, p.position / p.length))
    }

    readonly property string mediaArt: {
        const p = root.mediaPlayer
        if (!p || !p.trackArtUrl)
            return ""
        const u = p.trackArtUrl
        return u.indexOf("://") !== -1 ? u : "file://" + u
    }

    readonly property var strings: ({
        es: {
            clock: "Reloj",
            greeting: "Buen día",
            system: "Sistema",
            cpu: "CPU",
            ram: "RAM",
            gpu: "GPU",
            battery: "Batería",
            control: "Centro de control",
            profile: "Perfil",
            hypernight: "Hypernight",
            hyperlight: "Hyperlight",
            network: "Red",
            wifi: "Wi-Fi",
            bluetooth: "Bluetooth",
            microphone: "Micrófono",
            dnd: "No molestar",
            night: "Luz nocturna",
            awake: "Mantener despierto",
            volume: "Volumen",
            brightness: "Brillo",
            media: "Reproduciendo",
            noMedia: "Sin reproducción",
            wallpaper: "Fondo de pantalla",
            chooseWallpaper: "Elige un fondo",
            lock: "Bloquear",
            suspend: "Suspender",
            logout: "Salir",
            charging: "Cargando",
            full: "Completa",
            discharging: "Descargando",
            connected: "Conectado",
            disconnected: "Sin conexión",
            on: "Activado",
            off: "Desactivado"
        },
        en: {
            clock: "Clock",
            greeting: "Good day",
            system: "System",
            cpu: "CPU",
            ram: "RAM",
            gpu: "GPU",
            battery: "Battery",
            control: "Control Center",
            profile: "Profile",
            hypernight: "Hypernight",
            hyperlight: "Hyperlight",
            network: "Network",
            wifi: "Wi-Fi",
            bluetooth: "Bluetooth",
            microphone: "Microphone",
            dnd: "Do not disturb",
            night: "Night light",
            awake: "Keep awake",
            volume: "Volume",
            brightness: "Brightness",
            media: "Now playing",
            noMedia: "Nothing playing",
            wallpaper: "Wallpaper",
            chooseWallpaper: "Choose a wallpaper",
            lock: "Lock",
            suspend: "Suspend",
            logout: "Log out",
            charging: "Charging",
            full: "Full",
            discharging: "Discharging",
            connected: "Connected",
            disconnected: "Disconnected",
            on: "On",
            off: "Off"
        }
    })

    function t(key) {
        const table = root.strings[root.uiLanguage] || root.strings.es
        const value = table[key]
        return value === undefined ? key : value
    }

    function alpha(hex, a) {
        if (!hex || hex.length < 7)
            return Qt.rgba(0, 0, 0, a)
        return Qt.rgba(parseInt(hex.substr(1, 2), 16) / 255,
                       parseInt(hex.substr(3, 2), 16) / 255,
                       parseInt(hex.substr(5, 2), 16) / 255,
                       a)
    }

    function mixWhite(hex, amount) {
        const r = parseInt(hex.substr(1, 2), 16)
        const g = parseInt(hex.substr(3, 2), 16)
        const b = parseInt(hex.substr(5, 2), 16)
        const mix = c => Math.round(c + (255 - c) * amount)
        return "#" + [mix(r), mix(g), mix(b)]
            .map(c => c.toString(16).padStart(2, "0")).join("")
    }

    function fmtTime(seconds) {
        const s = Math.max(0, Math.floor(seconds || 0))
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0")
    }

    function dayLabel(date) {
        const days = root.uiLanguage === "en"
            ? ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
            : ["domingo", "lunes", "martes", "miércoles", "jueves", "viernes", "sábado"]
        const months = root.uiLanguage === "en"
            ? ["January", "February", "March", "April", "May", "June",
               "July", "August", "September", "October", "November", "December"]
            : ["enero", "febrero", "marzo", "abril", "mayo", "junio",
               "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre"]
        return days[date.getDay()] + ", " + date.getDate() + " " + months[date.getMonth()]
    }

    function batteryIcon() {
        if (root.batteryStatus === "Charging")
            return "\uf0e7"
        if (root.batteryLevel >= 90)
            return "\uf240"
        if (root.batteryLevel >= 65)
            return "\uf241"
        if (root.batteryLevel >= 40)
            return "\uf242"
        if (root.batteryLevel >= 15)
            return "\uf243"
        return "\uf244"
    }

    function batteryStateLabel() {
        if (root.batteryStatus === "Charging")
            return root.t("charging")
        if (root.batteryStatus === "Full")
            return root.t("full")
        return root.t("discharging")
    }

    function wifiIcon() {
        if (!root.wifiOn)
            return "\uf05e"
        return root.wifiSsid.length > 0 ? "\uf1eb" : "\uf05e"
    }

    // ------------------------------------------------------------------ tema
    FileView {
        id: themeFile
        path: root.home + "/.config/quickshell/theme.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const parsed = JSON.parse(themeFile.text())
                if (parsed && parsed.accent) {
                    root.theme = parsed
                    root.accentMode = parsed.accentMode === "auto" ? "auto" : "manual"
                }
                if (!root.accentInitialized) {
                    root.accentInitialized = true
                    if (root.accentMode === "auto")
                        accentStartTimer.restart()
                    else
                        root.applyAccent(root.theme.accent, "manual")
                }
            } catch (e) {
                console.warn("theme.json invalido:", e)
            }
        }
    }

    FileView {
        id: settingsFile
        path: root.home + "/.config/quickshell/settings.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const s = JSON.parse(settingsFile.text())
                if (!root.uiLanguageInitialized
                        && (s.uiLanguage === "en" || s.uiLanguage === "es")) {
                    root.uiLanguage = s.uiLanguage
                    root.uiLanguageInitialized = true
                }
                if (!root.nightLightInitialized) {
                    if (typeof s.nightLightOn === "boolean")
                        root.nightLightOn = s.nightLightOn
                    if (typeof s.nightLightTemp === "number")
                        root.nightLightTemp = Math.max(3000, Math.min(6500,
                            Math.round(s.nightLightTemp)))
                    root.nightLightInitialized = true
                    nightLightApplyTimer.restart()
                }
            } catch (e) {
            }
        }
    }

    FileView {
        id: wallpaperFile
        path: root.home + "/.config/quickshell/wallpaper.json"
        watchChanges: true
        onFileChanged: accentDebounce.restart()
    }

    Process {
        id: wpListProc
        command: [root.home + "/.config/quickshell/scripts/list-wallpapers.sh"]
        stdout: StdioCollector {
            onStreamFinished: {
                const rows = []
                for (const line of this.text.trim().split("\n")) {
                    const parts = line.split("\t")
                    if (parts.length >= 3)
                        rows.push({ name: parts[0], path: parts[1], thumb: parts[2] })
                }
                root.wallpapers = rows
            }
        }
    }

    FileView {
        id: profileFile
        path: root.home + "/.config/hypr/.profile"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const value = profileFile.text().trim()
            root.profile = value === "hyperlight" ? "hyperlight" : "hypernight"
        }
    }

    FileView {
        id: hyprStateFile
        path: root.home + "/.config/hypr/conf/control-center.lua"
        preload: true
    }

    // ------------------------------------------------------- fullscreen
    Process {
        id: clientsProc
        command: ["hyprctl", "-j", "clients"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const list = JSON.parse(this.text)
                    const mons = Hyprland.monitors.values
                    const fs = {}
                    for (const c of list) {
                        if (c.fullscreen < 2)
                            continue
                        const mon = mons.find(m => m.id === c.monitor)
                        if (!mon)
                            continue
                        const wsId = mon.activeWorkspace ? mon.activeWorkspace.id : -1
                        if (c.workspace.id === wsId)
                            fs[mon.name] = true
                    }
                    root.fullscreenMonitors = fs
                } catch (e) {
                }
            }
        }
    }

    Timer {
        interval: 700
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!clientsProc.running)
            clientsProc.running = true
    }

    // --------------------------------------------------------------- acento
    Process {
        id: accentProc
        command: [root.home + "/.config/quickshell/scripts/accent-from-wallpaper.sh"]
        stdout: StdioCollector {
            onStreamFinished: {
                const c = this.text.trim()
                if (!/^#[0-9a-fA-F]{6}$/.test(c))
                    return
                if (root.accentMode === "auto")
                    root.applyAccent(c, "auto")
            }
        }
    }

    Timer {
        id: accentStartTimer
        interval: 900
        repeat: false
        onTriggered: if (!accentProc.running)
            accentProc.running = true
    }

    Timer {
        id: accentDebounce
        interval: 600
        repeat: false
        onTriggered: if (root.accentMode === "auto" && !accentProc.running)
            accentProc.running = true
    }

    Process {
        id: hyprAccentProc
        command: ["true"]
    }

    Process {
        id: kbLayoutProc
        command: ["hyprctl", "-j", "devices"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(this.text)
                    const list = d.keyboards || []
                    const main = list.find(k => k.main === true)
                                 || list.find(k => k.layout && k.layout.length > 0)
                    if (main) {
                        const i = Number(main.active_layout_index)
                        if (!isNaN(i) && i >= 0)
                            root.keyboardLayoutIndex = i
                    }
                } catch (e) {
                }
            }
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!kbLayoutProc.running)
            kbLayoutProc.running = true
    }

    function hyprStateText(hex, soft, layoutIndex) {
        const a = hex.substr(1)
        const b = soft.substr(1)
        return "-- Generado por el Control Center de Quickshell. No editar a mano.\n"
             + "hl.config({\n"
             + "    general = {\n"
             + "        col = {\n"
             + "            active_border = { colors = { \"rgba(" + a + "ff)\", \"rgba(" + b + "ff)\" }, angle = 45 },\n"
             + "        },\n"
             + "    },\n"
             + "    decoration = {\n"
             + "        glow = {\n"
             + "            color = \"rgba(" + a + "4d)\",\n"
             + "            color_inactive = \"rgba(" + a + "1a)\",\n"
             + "        },\n"
             + "    },\n"
             + "    input = {\n"
             + "        kb_layout = \"us,latam\",\n"
             + "    },\n"
             + "})\n"
             + "\n"
             + "hl.on(\"hyprland.start\", function()\n"
             + "    hl.exec_cmd(\"hyprctl switchxkblayout all " + layoutIndex + "\")\n"
             + "end)\n"
    }

    function applyAccent(hex, mode) {
        if (!hex || hex.length < 7)
            return
        const nextMode = mode || root.accentMode
        root.accentMode = nextMode
        const soft = root.mixWhite(hex, 0.30)
        let parsed = {}
        try {
            parsed = JSON.parse(themeFile.text())
        } catch (e) {
            parsed = Object.assign({}, root.theme)
        }
        parsed.accent = hex
        parsed.accentSoft = soft
        parsed.accentDim = hex + "33"
        parsed.accentMode = nextMode
        root.theme = parsed
        themeFile.setText(JSON.stringify(parsed, null, 4) + "\n")

        const a = hex.substr(1)
        const b = soft.substr(1)
        const code = 'hl.config({ general = { col = { active_border = { colors = { "rgba('
                   + a + 'ff)", "rgba(' + b + 'ff)" }, angle = 45 } } }, decoration = { glow = { color = "rgba('
                   + a + '4d)", color_inactive = "rgba(' + a + '1a)" } } })'
        hyprAccentProc.command = ["hyprctl", "eval", code]
        hyprAccentProc.running = true
        hyprStateFile.setText(root.hyprStateText(hex, soft, root.keyboardLayoutIndex))
    }

    // ------------------------------------------------------------ cpu / ram
    FileView {
        id: statFile
        path: "/proc/stat"
        onLoaded: {
            const line = statFile.text().split("\n")[0].trim().split(/\s+/)
            const vals = line.slice(1).map(Number)
            const idle = vals[3] + (vals[4] || 0)
            const total = vals.reduce((a, b) => a + b, 0)
            if (root.prevCpu.total > 0) {
                const dt = total - root.prevCpu.total
                const di = idle - root.prevCpu.idle
                if (dt > 0)
                    root.cpuUsage = Math.max(0, Math.min(100, 100 * (1 - di / dt)))
            }
            root.prevCpu = { total: total, idle: idle }
        }
    }

    FileView {
        id: memFile
        path: "/proc/meminfo"
        onLoaded: {
            const text = memFile.text()
            const total = /MemTotal:\s+(\d+)/.exec(text)
            const avail = /MemAvailable:\s+(\d+)/.exec(text)
            if (total && avail)
                root.memUsage = 100 * (1 - Number(avail[1]) / Number(total[1]))
        }
    }

    Process {
        id: gpuProc
        command: ["python3", root.home + "/.config/quickshell/gpu-usage"]
        stdout: StdioCollector {
            onStreamFinished: {
                const v = parseInt(this.text.trim())
                if (!isNaN(v))
                    root.gpuUsage = v
            }
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            statFile.reload()
            memFile.reload()
        }
    }

    Timer {
        interval: 4000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!gpuProc.running)
            gpuProc.running = true
    }

    // -------------------------------------------------------------- batería
    FileView {
        id: batteryCapFile
        path: "/sys/class/power_supply/BAT0/capacity"
        onLoaded: {
            const v = parseInt(batteryCapFile.text().trim())
            if (!isNaN(v))
                root.batteryLevel = v
        }
    }

    FileView {
        id: batteryStatusFile
        path: "/sys/class/power_supply/BAT0/status"
        onLoaded: root.batteryStatus = batteryStatusFile.text().trim()
    }

    Timer {
        interval: 10000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            batteryCapFile.reload()
            batteryStatusFile.reload()
        }
    }

    // --------------------------------------------------------------- audio
    Process {
        id: volumeProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        stdout: StdioCollector {
            onStreamFinished: {
                const text = this.text.trim()
                const m = /Volume:\s+([0-9.]+)/.exec(text)
                if (m) {
                    root.volumePercent = Math.round(Number(m[1]) * 100)
                    root.volumeMuted = text.indexOf("MUTED") !== -1
                }
            }
        }
    }

    Process {
        id: volumeSetProc
        command: ["true"]
    }

    Timer {
        interval: 1800
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!volumeProc.running)
            volumeProc.running = true
    }

    function setVolume(percent) {
        const v = Math.max(0, Math.min(100, Math.round(percent)))
        root.volumePercent = v
        root.volumeMuted = false
        volumeSetProc.command = ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", v + "%"]
        volumeSetProc.running = true
    }

    function toggleMute() {
        volumeSetProc.command = ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]
        volumeSetProc.running = true
    }

    Process {
        id: micProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SOURCE@"]
        stdout: StdioCollector {
            onStreamFinished: {
                const text = this.text.trim()
                const m = /Volume:\s+([0-9.]+)/.exec(text)
                if (m) {
                    root.micVolume = Math.round(Number(m[1]) * 100)
                    root.micMuted = text.indexOf("MUTED") !== -1
                }
            }
        }
    }

    Process {
        id: micMuteProc
        command: ["wpctl", "set-mute", "@DEFAULT_AUDIO_SOURCE@", "toggle"]
        onExited: if (!micProc.running)
            micProc.running = true
    }

    function toggleMic() {
        micMuteProc.running = true
    }

    Timer {
        interval: 4000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!micProc.running)
            micProc.running = true
    }

    // ------------------------------------------------------------ brillo
    Process {
        id: brightnessGetProc
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = this.text.trim().split(",")
                const pct = parts.length > 3 ? parseInt(parts[3]) : NaN
                if (!isNaN(pct))
                    root.brightness = pct
            }
        }
    }

    Process {
        id: brightnessSetProc
        command: ["true"]
    }

    Timer {
        interval: 4000
        running: root.ccOpen
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!brightnessGetProc.running)
            brightnessGetProc.running = true
    }

    function setBrightness(percent) {
        const v = Math.max(1, Math.min(100, Math.round(percent)))
        root.brightness = v
        brightnessSetProc.command = ["brightnessctl", "set", v + "%"]
        brightnessSetProc.running = true
    }

    // --------------------------------------------------------------- red
    Process {
        id: wifiProc
        command: ["sh", "-c",
            "nmcli -t -f WIFI,STATE general 2>/dev/null; " +
            "nmcli -t -f NAME,TYPE,DEVICE connection show --active 2>/dev/null " +
            "| grep ':802-11-wireless:' | cut -d: -f1 | head -n1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.trim().split("\n")
                root.wifiOn = lines.length > 0 && lines[0].indexOf("enabled") !== -1
                root.wifiSsid = lines.length > 1 ? lines[1].trim() : ""
            }
        }
    }

    Process {
        id: wifiToggleProc
        command: ["true"]
    }

    Timer {
        interval: 10000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!wifiProc.running)
            wifiProc.running = true
    }

    function toggleWifi() {
        wifiToggleProc.command = ["nmcli", "radio", "wifi", root.wifiOn ? "off" : "on"]
        wifiToggleProc.running = true
        wifiRefresh.restart()
    }

    Timer {
        id: wifiRefresh
        interval: 1200
        repeat: false
        onTriggered: if (!wifiProc.running)
            wifiProc.running = true
    }

    // ------------------------------------------------------- bluetooth / dnd
    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.btOn = root.btAdapter ? root.btAdapter.enabled : false
    }

    function toggleBluetooth() {
        if (root.btAdapter)
            root.btAdapter.enabled = !root.btAdapter.enabled
    }

    Process {
        id: dndGetProc
        command: ["dunstctl", "is-paused"]
        stdout: StdioCollector {
            onStreamFinished: root.dnd = this.text.trim() === "true"
        }
    }

    Process {
        id: dndSetProc
        command: ["dunstctl", "set-paused", "toggle"]
        onExited: if (!dndGetProc.running)
            dndGetProc.running = true
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!dndGetProc.running)
            dndGetProc.running = true
    }

    function toggleDnd() {
        dndSetProc.running = true
    }

    // --------------------------------------------------------- luz nocturna
    Process {
        id: nightLightProc
        command: ["true"]
    }

    Timer {
        id: nightLightApplyTimer
        interval: 250
        repeat: false
        onTriggered: root.applyNightLight()
    }

    Timer {
        id: nightLightSaveTimer
        interval: 450
        repeat: false
        onTriggered: root.saveNightLight()
    }

    function applyNightLight() {
        if (root.nightLightOn) {
            nightLightProc.command = ["sh", "-c",
                "pgrep -x hyprsunset >/dev/null 2>&1 || (setsid hyprsunset >/dev/null 2>&1 &); " +
                "sleep 0.25; hyprctl hyprsunset temperature " + root.nightLightTemp + " >/dev/null 2>&1"]
        } else {
            nightLightProc.command = ["sh", "-c",
                "pgrep -x hyprsunset >/dev/null 2>&1 && hyprctl hyprsunset identity >/dev/null 2>&1"]
        }
        nightLightProc.running = true
    }

    function saveNightLight() {
        let s = {}
        try {
            s = JSON.parse(settingsFile.text())
        } catch (e) {
            s = {}
        }
        s.nightLightOn = root.nightLightOn
        s.nightLightTemp = root.nightLightTemp
        settingsFile.setText(JSON.stringify(s, null, 4) + "\n")
    }

    function toggleNightLight() {
        root.nightLightOn = !root.nightLightOn
        nightLightApplyTimer.restart()
        nightLightSaveTimer.restart()
    }

    // ------------------------------------------------------------- perfil
    function toggleProfile() {
        Quickshell.execDetached(["hypr-profile", "toggle"])
    }

    function setProfile(name) {
        if (name === root.profile)
            return
        Quickshell.execDetached(["hypr-profile", name])
    }

    // --------------------------------------------------------------- dock
    function revealDock() {
        root.dockRevealed = true
    }

    function hideDock() {
        if (!root.dockHovered)
            root.dockRevealed = false
    }

    Timer {
        interval: root.dockHideDelay
        running: root.dockRevealed && !root.dockHovered
        repeat: false
        onTriggered: root.hideDock()
    }

    // -------------------------------------------------------- centro control
    function openCC(monitorName) {
        root.ccMonitor = monitorName.length > 0
            ? monitorName
            : (Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "")
        root.ccOpen = true
    }

    function toggleCC(monitorName) {
        if (root.ccOpen) {
            root.ccOpen = false
            return
        }
        root.openCC(monitorName)
    }

    function openWallpapers(monitorName) {
        root.wpMonitor = monitorName.length > 0
            ? monitorName
            : (Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "")
        root.wpOpen = true
        if (root.wallpapers.length === 0 && !wpListProc.running)
            wpListProc.running = true
    }

    function toggleWallpapers() {
        if (root.wpOpen)
            root.wpOpen = false
        else
            root.openWallpapers("")
    }

    function applyWallpaper(path) {
        if (!path)
            return
        Quickshell.execDetached([root.home + "/.config/quickshell/scripts/wallpaper-set.sh",
                                 root.wpMonitor, path])
        root.wpOpen = false
    }

    Timer {
        interval: 1000
        running: root.ccOpen
        repeat: true
        onTriggered: root.tick++
    }

    Timer {
        interval: 3000
        running: root.ccOpen
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!volumeProc.running) volumeProc.running = true
            if (!wifiProc.running) wifiProc.running = true
            if (!dndGetProc.running) dndGetProc.running = true
            if (!brightnessGetProc.running) brightnessGetProc.running = true
        }
    }

    IpcHandler {
        target: "cc"

        function toggle(): void { root.toggleCC("") }
        function open(): void { root.openCC("") }
        function close(): void { root.ccOpen = false }
        function wallpaper(): void { root.toggleWallpapers() }
        function wallclose(): void { root.wpOpen = false }
        function wallset(path: string): void { root.applyWallpaper(path) }
        function power(mode: string): void { }
        function profile(name: string): void { root.setProfile(name) }
    }

    // --------------------------------------------------------- componentes
    component HosIconButton: Rectangle {
        id: iconButton
        property string icon: ""
        property bool active: false
        property bool alert: false
        signal activated()

        width: 28
        height: 28
        radius: 14
        color: iconButton.active ? root.alpha(root.theme.accent, 0.18)
                                 : (iconHover.hovered ? root.alpha(root.theme.surfaceHigh, 0.8)
                                                      : "transparent")
        border.width: iconButton.active ? 1 : 0
        border.color: root.alpha(root.theme.accent, 0.35)

        Text {
            anchors.centerIn: parent
            text: iconButton.icon
            color: iconButton.alert ? root.theme.red
                 : iconButton.active ? root.theme.accent
                 : root.alpha(root.theme.text, 0.9)
            font.family: root.iconFont
            font.pixelSize: 11
        }

        HoverHandler { id: iconHover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: iconButton.activated() }

        Behavior on color {
            ColorAnimation { duration: 140 }
        }
    }

    component HosSlider: Item {
        id: slider
        property string icon: ""
        property string label: ""
        property real value: 0
        property real minValue: 0
        property real maxValue: 100
        property real step: 5
        signal moved(real value)

        implicitHeight: 46

        Text {
            id: sliderIcon
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: 26
            text: slider.icon
            color: root.alpha(root.theme.accent, 0.9)
            font.family: root.iconFont
            font.pixelSize: 14
            horizontalAlignment: Text.AlignHCenter
        }

        Text {
            id: sliderLabel
            anchors.left: sliderIcon.right
            anchors.leftMargin: 10
            anchors.top: parent.top
            anchors.topMargin: 3
            text: slider.label
            color: root.alpha(root.theme.subtext, 0.9)
            font.family: root.uiFont
            font.pixelSize: 10
        }

        Text {
            id: sliderPct
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.topMargin: 3
            text: Math.round(slider.value) + "%"
            color: root.theme.text
            font.family: root.uiFont
            font.pixelSize: 10
            font.bold: true
        }

        Rectangle {
            id: track
            anchors.left: sliderIcon.right
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 3
            height: 20
            radius: 10
            color: root.alpha(root.theme.surfaceHigh, 0.75)

            readonly property real ratio: Math.max(0, Math.min(1,
                (slider.value - slider.minValue) / Math.max(1, slider.maxValue - slider.minValue)))

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: Math.max(20, parent.width * parent.ratio)
                radius: 10
                color: root.alpha(root.theme.accent, 0.28)
            }

            Rectangle {
                width: 22
                height: 22
                radius: 11
                anchors.verticalCenter: parent.verticalCenter
                x: Math.max(0, Math.min(track.width - width,
                                        track.width * track.ratio - width / 2))
                color: root.theme.accent
                border.width: 3
                border.color: root.alpha(root.theme.bg, 0.75)
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.SizeHorCursor

                function apply(x) {
                    const ratio = Math.max(0, Math.min(1, x / width))
                    slider.moved(slider.minValue + ratio * (slider.maxValue - slider.minValue))
                }

                onPressed: mouse => apply(mouse.x)
                onPositionChanged: mouse => { if (pressed) apply(mouse.x) }
                onWheel: wheel => {
                    const next = slider.value + (wheel.angleDelta.y > 0 ? slider.step : -slider.step)
                    slider.moved(Math.max(slider.minValue, Math.min(slider.maxValue, next)))
                }
            }
        }
    }

    component HosToggle: Rectangle {
        id: toggle
        property string icon: ""
        property string label: ""
        property string sub: ""
        property bool active: false
        signal activated()

        height: 62
        radius: 20
        color: toggle.active ? root.alpha(root.theme.accent, 0.16)
                             : root.alpha(root.theme.surface, 0.72)
        border.width: 1
        border.color: toggle.active ? root.alpha(root.theme.accent, 0.45)
                                    : root.alpha(root.theme.outline, 0.14)

        Rectangle {
            id: toggleIcon
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 36
            height: 36
            radius: 13
            color: toggle.active ? root.alpha(root.theme.accent, 0.22)
                                 : root.alpha(root.theme.surfaceHigh, 0.85)

            Text {
                anchors.centerIn: parent
                text: toggle.icon
                color: toggle.active ? root.theme.accent : root.alpha(root.theme.text, 0.8)
                font.family: root.iconFont
                font.pixelSize: 14
            }
        }

        Column {
            anchors.left: toggleIcon.right
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Text {
                width: parent.width
                text: toggle.label
                color: root.theme.text
                font.family: root.uiFont
                font.pixelSize: 11
                font.bold: true
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                text: toggle.sub
                color: toggle.active ? root.alpha(root.theme.accentSoft, 0.95)
                                     : root.alpha(root.theme.subtext, 0.7)
                font.family: root.uiFont
                font.pixelSize: 9
                elide: Text.ElideRight
            }
        }

        HoverHandler { cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: toggle.activated() }

        Behavior on color {
            ColorAnimation { duration: 150 }
        }
    }

    // ------------------------------------------------------------- reloj
    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    // --------------------------------------------------------- widgets
    Variants {
        model: Quickshell.screens

        delegate: PanelWindow {
            id: clockWidget
            required property var modelData

            screen: modelData
            visible: true
            color: "transparent"

            anchors {
                top: true
                left: true
            }
            margins {
                top: 72
                left: 42
            }
            implicitWidth: 330
            implicitHeight: 168

            WlrLayershell.namespace: "quickshell-hyperlight-clock"
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore

            Rectangle {
                anchors.fill: parent
                radius: 30
                color: root.alpha(root.theme.bg, 0.52)
                border.width: 1
                border.color: root.alpha(root.theme.accent, 0.16)

                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: 24
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        text: Qt.formatDateTime(clock.date, "HH:mm")
                        color: root.theme.text
                        font.family: root.uiFont
                        font.pixelSize: 58
                        font.weight: Font.Medium
                    }

                    Text {
                        text: root.dayLabel(clock.date)
                        color: root.alpha(root.theme.subtext, 0.85)
                        font.family: root.uiFont
                        font.pixelSize: 13
                    }
                }

                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 22
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 18
                    text: root.t("greeting") + " · " + root.profile
                    color: root.alpha(root.theme.accent, 0.85)
                    font.family: root.uiFont
                    font.pixelSize: 10
                    font.bold: true
                }
            }
        }
    }

    Variants {
        model: Quickshell.screens

        delegate: PanelWindow {
            id: statsWidget
            required property var modelData

            screen: modelData
            visible: true
            color: "transparent"

            anchors {
                top: true
                right: true
            }
            margins {
                top: 72
                right: 42
            }
            implicitWidth: 286
            implicitHeight: 184

            WlrLayershell.namespace: "quickshell-hyperlight-stats"
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore

            Rectangle {
                anchors.fill: parent
                radius: 30
                color: root.alpha(root.theme.bg, 0.52)
                border.width: 1
                border.color: root.alpha(root.theme.accent, 0.16)

                Column {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 9

                    Text {
                        text: root.t("system")
                        color: root.alpha(root.theme.subtext, 0.85)
                        font.family: root.uiFont
                        font.pixelSize: 10
                        font.bold: true
                    }

                    Repeater {
                        model: [
                            { label: root.t("cpu"), value: root.cpuUsage },
                            { label: root.t("ram"), value: root.memUsage },
                            { label: root.t("gpu"), value: root.gpuUsage }
                        ]

                        delegate: Item {
                            required property var modelData
                            width: parent.width
                            height: 22

                            Text {
                                anchors.left: parent.left
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.label
                                color: root.alpha(root.theme.text, 0.85)
                                font.family: root.uiFont
                                font.pixelSize: 9
                                width: 30
                            }

                            Rectangle {
                                anchors.left: parent.left
                                anchors.leftMargin: 36
                                anchors.right: statValue.left
                                anchors.rightMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                height: 6
                                radius: 3
                                color: root.alpha(root.theme.surfaceHigh, 0.9)

                                Rectangle {
                                    width: parent.width * Math.max(0, Math.min(100, modelData.value)) / 100
                                    height: parent.height
                                    radius: 3
                                    color: modelData.value > 85 ? root.theme.red : root.theme.accent
                                }
                            }

                            Text {
                                id: statValue
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                text: Math.round(modelData.value) + "%"
                                color: root.theme.text
                                font.family: root.uiFont
                                font.pixelSize: 9
                                font.bold: true
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 1
                        color: root.alpha(root.theme.outline, 0.12)
                    }

                    Item {
                        width: parent.width
                        height: 24

                        Text {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.batteryIcon()
                            color: root.batteryLevel <= 15 ? root.theme.red : root.theme.accent
                            font.family: root.iconFont
                            font.pixelSize: 13
                        }

                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 22
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.batteryLevel + "% · " + root.batteryStateLabel()
                            color: root.alpha(root.theme.text, 0.9)
                            font.family: root.uiFont
                            font.pixelSize: 10
                            font.bold: true
                        }
                    }
                }
            }
        }
    }

    // -------------------------------------------------------------- píldora
    Variants {
        model: Quickshell.screens

        delegate: PanelWindow {
            id: pillWindow
            required property var modelData

            readonly property var hyprMon: Hyprland.monitors.values.find(m => m.name === modelData.name)
            readonly property int activeWs: hyprMon && hyprMon.activeWorkspace
                                                ? hyprMon.activeWorkspace.id : 1
            readonly property var focusedTop: Hyprland.toplevels.values.find(t => t.activated)

            screen: modelData
            visible: !root.fullscreenMonitors[modelData.name]
            color: "transparent"

            anchors {
                top: true
                left: true
                right: true
            }
            margins.top: 8
            implicitHeight: 34

            WlrLayershell.namespace: "quickshell-hyperlight-bar"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Auto

            IdleInhibitor {
                enabled: root.keepAwake
                window: pillWindow
            }

            Rectangle {
                id: pill
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                height: 34
                width: pillRow.implicitWidth + 22
                radius: 17
                color: root.alpha(root.theme.bg, 0.84)
                border.width: 1
                border.color: root.alpha(root.theme.accent, 0.22)

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.toggleCC(pillWindow.modelData.name)
                }

                RowLayout {
                    id: pillRow
                    anchors.centerIn: parent
                    spacing: 6

                    Rectangle {
                        Layout.preferredWidth: 22
                        Layout.preferredHeight: 22
                        radius: 11
                        color: root.alpha(root.theme.accent, 0.18)

                        Text {
                            anchors.centerIn: parent
                            text: pillWindow.activeWs
                            color: root.theme.accent
                            font.family: root.uiFont
                            font.pixelSize: 10
                            font.bold: true
                        }
                    }

                    Text {
                        text: pillWindow.focusedTop
                              ? (pillWindow.focusedTop.title || pillWindow.focusedTop.class || "")
                              : "Hyperlight"
                        color: root.alpha(root.theme.text, 0.9)
                        font.family: root.uiFont
                        font.pixelSize: 10
                        font.bold: true
                        elide: Text.ElideRight
                        Layout.maximumWidth: 170
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 16
                        color: root.alpha(root.theme.outline, 0.2)
                    }

                    Text {
                        text: Qt.formatDateTime(clock.date, "HH:mm")
                        color: root.theme.text
                        font.family: root.uiFont
                        font.pixelSize: 11
                        font.bold: true
                    }

                    Text {
                        text: Qt.formatDateTime(clock.date, "ss")
                        color: root.alpha(root.theme.accent, 0.9)
                        font.family: root.uiFont
                        font.pixelSize: 8
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 16
                        color: root.alpha(root.theme.outline, 0.2)
                    }

                    HosIconButton {
                        icon: root.wifiIcon()
                        active: root.wifiOn
                        onActivated: root.toggleCC(pillWindow.modelData.name)
                    }

                    HosIconButton {
                        icon: root.volumeMuted ? "\uf026" : "\uf028"
                        active: root.volumePercent > 0 && !root.volumeMuted
                        onActivated: root.toggleCC(pillWindow.modelData.name)
                    }

                    Text {
                        text: root.volumePercent + "%"
                        color: root.alpha(root.theme.text, 0.85)
                        font.family: root.uiFont
                        font.pixelSize: 8
                        Layout.preferredWidth: 26
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 16
                        color: root.alpha(root.theme.outline, 0.2)
                    }

                    Text {
                        text: root.batteryIcon()
                        color: root.batteryLevel <= 15 ? root.theme.red : root.theme.accent
                        font.family: root.iconFont
                        font.pixelSize: 11
                    }

                    Text {
                        text: root.batteryLevel + "%"
                        color: root.alpha(root.theme.text, 0.9)
                        font.family: root.uiFont
                        font.pixelSize: 8
                        font.bold: true
                    }

                    Rectangle {
                        Layout.preferredWidth: 26
                        Layout.preferredHeight: 22
                        radius: 11
                        color: root.profile === "hyperlight"
                               ? root.alpha(root.theme.accent, 0.22)
                               : root.alpha(root.theme.surfaceHigh, 0.75)
                        border.width: 1
                        border.color: root.alpha(root.theme.accent, 0.35)

                        Text {
                            anchors.centerIn: parent
                            text: root.profile === "hyperlight" ? "L" : "N"
                            color: root.profile === "hyperlight" ? root.theme.accent
                                                              : root.alpha(root.theme.subtext, 0.9)
                            font.family: root.uiFont
                            font.pixelSize: 10
                            font.bold: true
                        }

                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: root.toggleCC(pillWindow.modelData.name) }
                    }
                }
            }
        }
    }

    // ----------------------------------------------------------------- dock
    Variants {
        model: Quickshell.screens

        delegate: PanelWindow {
            id: dockWindow
            required property var modelData

            readonly property var apps: [
                { name: "Kitty", icon: "kitty", match: "kitty", exec: "kitty" },
                { name: "Dolphin", icon: "org.kde.dolphin", match: "dolphin", exec: "dolphin" },
                { name: "Firefox", icon: "firefox", match: "firefox", exec: "firefox" },
                { name: "Discord", icon: "discord", match: "discord", exec: "discord" },
                { name: "Audio", icon: "multimedia-volume-control", match: "pavucontrol", exec: "pavucontrol" }
            ]

            screen: modelData
            // Con un Short cargado la ventana se queda mapeada aunque el dock
            // esté oculto: así conserva la zona exclusiva y el viewport no
            // cambia (YouTube Shorts salta de vídeo al redimensionar).
            visible: !root.fullscreenMonitors[modelData.name]
                     && (root.dockRevealed || root.shortLoaded)
            color: "transparent"

            anchors {
                bottom: true
                left: true
                right: true
            }
            margins.bottom: 8
            implicitHeight: 52

            // Sin entrada cuando el dock está oculto, para que los clics
            // pasen a la ventana de debajo.
            mask: Region {
                width: root.dockRevealed ? dockWindow.width : 0
                height: root.dockRevealed ? dockWindow.height : 0
            }

            WlrLayershell.namespace: "quickshell-hyperlight-dock"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Auto

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                visible: root.dockRevealed
                height: 52
                width: dockRow.implicitWidth + 24
                radius: 21
                color: root.alpha(root.theme.bg, 0.86)
                border.width: 1
                border.color: root.alpha(root.theme.accent, 0.22)

                HoverHandler {
                    onHoveredChanged: root.dockHovered = hovered
                }

                RowLayout {
                    id: dockRow
                    anchors.centerIn: parent
                    spacing: 8

                    Repeater {
                        model: dockWindow.apps

                        delegate: Item {
                            required property var modelData
                            Layout.preferredWidth: 38
                            Layout.preferredHeight: 38

                            readonly property var running: Hyprland.toplevels.values.find(
                                t => (t.class || "").toLowerCase().indexOf(modelData.match) !== -1)

                            Rectangle {
                                anchors.fill: parent
                                radius: 13
                                color: appHover.hovered ? root.alpha(root.theme.accent, 0.18)
                                                        : root.alpha(root.theme.surface, 0.72)
                                border.width: 1
                                border.color: running ? root.alpha(root.theme.accent, 0.5)
                                                      : root.alpha(root.theme.outline, 0.12)

                                Image {
                                    anchors.centerIn: parent
                                    width: 22
                                    height: 22
                                    source: Quickshell.iconPath(modelData.icon, true)
                                    visible: source !== ""
                                    smooth: true
                                }

                                Text {
                                    anchors.centerIn: parent
                                    visible: !Quickshell.hasThemeIcon(modelData.icon)
                                    text: modelData.name.substring(0, 1)
                                    color: root.alpha(root.theme.text, 0.9)
                                    font.family: root.uiFont
                                    font.pixelSize: 12
                                    font.bold: true
                                }
                            }

                            Rectangle {
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: -4
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: running ? 4 : 0
                                height: 4
                                radius: 2
                                color: root.theme.accent
                            }

                            HoverHandler { id: appHover; cursorShape: Qt.PointingHandCursor }

                            TapHandler {
                                onTapped: {
                                    const t = Hyprland.toplevels.values.find(
                                        x => (x.class || "").toLowerCase().indexOf(modelData.match) !== -1)
                                    if (t) {
                                        const addr = t.address.indexOf("0x") === 0
                                                     ? t.address : "0x" + t.address
                                        Hyprland.dispatch('hl.dsp.focus({ window = "address:' + addr + '" })')
                                    } else {
                                        Quickshell.execDetached(["sh", "-c", modelData.exec])
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 28
                        color: root.alpha(root.theme.outline, 0.18)
                    }

                    Item {
                        Layout.preferredWidth: 38
                        Layout.preferredHeight: 38

                        Rectangle {
                            anchors.fill: parent
                            radius: 13
                            color: launcherHover.hovered ? root.alpha(root.theme.accent, 0.2)
                                                         : root.alpha(root.theme.surfaceHigh, 0.65)

                            Image {
                                id: launcherIcon
                                anchors.centerIn: parent
                                width: 22
                                height: 22
                                source: "file:///usr/share/icons/cachyos.svg"
                                sourceSize.width: 22
                                sourceSize.height: 22
                                fillMode: Image.PreserveAspectFit
                                smooth: true
                                asynchronous: true
                                visible: status === Image.Ready
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: launcherIcon.status !== Image.Ready
                                text: "C"
                                color: root.theme.accent
                                font.family: root.uiFont
                                font.pixelSize: 13
                                font.bold: true
                            }
                        }

                        HoverHandler { id: launcherHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler {
                            onTapped: Quickshell.execDetached(
                                ["sh", "-c", root.home + "/.config/quickshell/scripts/launcher.sh"])
                        }
                    }
                }
            }
        }
    }

    // ------------------------------------------------- franja del dock
    // Zona invisible de 8 px en el borde inferior: revela el dock al pasar el
    // mouse y lo mantiene visible mientras el puntero siga ahí.
    Variants {
        model: Quickshell.screens

        delegate: PanelWindow {
            required property var modelData

            screen: modelData
            visible: !root.fullscreenMonitors[modelData.name]
            color: "transparent"

            anchors {
                bottom: true
                left: true
                right: true
            }
            implicitHeight: 8

            WlrLayershell.namespace: "quickshell-hyperlight-dock-edge"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore

            Item {
                anchors.fill: parent

                HoverHandler {
                    onHoveredChanged: {
                        if (hovered) {
                            root.dockHovered = true
                            root.revealDock()
                        } else {
                            root.dockHovered = false
                        }
                    }
                }
            }
        }
    }

    // ------------------------------------------------------ centro control
    Variants {
        model: Quickshell.screens

        delegate: PanelWindow {
            id: ccWindow
            required property var modelData

            screen: modelData
            visible: root.ccOpen && root.ccMonitor === modelData.name
            color: "transparent"

            anchors {
                top: true
                left: true
                right: true
                bottom: true
            }

            WlrLayershell.namespace: "quickshell-hyperlight-cc"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: (root.ccOpen && root.ccMonitor === modelData.name)
                                         ? WlrKeyboardFocus.Exclusive
                                         : WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore

            Rectangle {
                anchors.fill: parent
                color: root.alpha("#000000", 0.42)
                opacity: root.ccOpen ? 1 : 0

                Behavior on opacity {
                    NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: root.ccOpen = false
                }
            }

            Rectangle {
                id: ccCard
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.topMargin: 66
                anchors.rightMargin: 18
                width: 404
                height: Math.min(ccColumn.implicitHeight + 36, parent.height - 84)
                radius: 30
                color: root.alpha(root.theme.bg, 0.96)
                border.width: 1
                border.color: root.alpha(root.theme.accent, 0.28)
                opacity: root.ccOpen ? 1 : 0

                Behavior on opacity {
                    NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.AllButtons
                    onWheel: wheel => wheel.accepted = true
                }

                FocusScope {
                    anchors.fill: parent
                    focus: root.ccOpen
                    Keys.onEscapePressed: root.ccOpen = false

                    Flickable {
                        id: ccFlick
                        anchors.fill: parent
                        anchors.margins: 18
                        contentWidth: width
                        contentHeight: ccColumn.implicitHeight
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        Connections {
                            target: root
                            function onCcOpenChanged() {
                                if (root.ccOpen)
                                    ccFlick.contentY = 0
                            }
                        }

                        Column {
                            id: ccColumn
                            width: ccFlick.width
                            spacing: 14

                            // cabecera
                            Item {
                                width: parent.width
                                height: 42

                                Column {
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 1

                                    Text {
                                        text: root.t("control")
                                        color: root.theme.text
                                        font.family: root.uiFont
                                        font.pixelSize: 20
                                        font.bold: true
                                    }

                                    Text {
                                        text: root.profile === "hyperlight" ? "Hyperlight" : root.t("hypernight")
                                        color: root.alpha(root.theme.accent, 0.9)
                                        font.family: root.uiFont
                                        font.pixelSize: 10
                                        font.bold: true
                                    }
                                }

                                Rectangle {
                                    id: ccCloseBtn
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    width: 26
                                    height: 26
                                    radius: 13
                                    color: closeHover.hovered ? root.alpha(root.theme.accent, 0.2)
                                                              : root.alpha(root.theme.surfaceHigh, 0.7)

                                    Text {
                                        anchors.centerIn: parent
                                        text: "\uf00d"
                                        color: root.alpha(root.theme.text, 0.85)
                                        font.family: root.iconFont
                                        font.pixelSize: 10
                                    }

                                    HoverHandler { id: closeHover; cursorShape: Qt.PointingHandCursor }
                                    TapHandler { onTapped: root.ccOpen = false }
                                }

                                Rectangle {
                                    anchors.right: ccCloseBtn.left
                                    anchors.rightMargin: 6
                                    anchors.top: parent.top
                                    width: 26
                                    height: 26
                                    radius: 13
                                    color: wpBtnHover.hovered ? root.alpha(root.theme.accent, 0.2)
                                                              : root.alpha(root.theme.surfaceHigh, 0.7)

                                    Text {
                                        anchors.centerIn: parent
                                        text: "\uf03e"
                                        color: root.alpha(root.theme.text, 0.85)
                                        font.family: root.iconFont
                                        font.pixelSize: 10
                                    }

                                    HoverHandler { id: wpBtnHover; cursorShape: Qt.PointingHandCursor }
                                    TapHandler {
                                        onTapped: {
                                            root.ccOpen = false
                                            root.openWallpapers(ccWindow.modelData.name)
                                        }
                                    }
                                }
                            }

                            // perfil
                            Rectangle {
                                width: parent.width
                                height: 82
                                radius: 22
                                color: root.alpha(root.theme.surface, 0.8)
                                border.width: 1
                                border.color: root.alpha(root.theme.accent, 0.2)

                                Column {
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 8

                                    Text {
                                        text: root.t("profile")
                                        color: root.alpha(root.theme.subtext, 0.9)
                                        font.family: root.uiFont
                                        font.pixelSize: 9
                                        font.bold: true
                                    }

                                    RowLayout {
                                        width: parent.width
                                        spacing: 8

                                        Repeater {
                                            model: [
                                                { id: "hypernight", label: root.t("hypernight") },
                                                { id: "hyperlight", label: root.t("hyperlight") }
                                            ]

                                            delegate: Rectangle {
                                                required property var modelData
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: 34
                                                radius: 12
                                                color: root.profile === modelData.id
                                                       ? root.alpha(root.theme.accent, 0.2)
                                                       : root.alpha(root.theme.bg, 0.6)
                                                border.width: 1
                                                border.color: root.profile === modelData.id
                                                              ? root.alpha(root.theme.accent, 0.55)
                                                              : root.alpha(root.theme.outline, 0.14)

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: modelData.label
                                                    color: root.profile === modelData.id
                                                           ? root.theme.accent
                                                           : root.alpha(root.theme.text, 0.85)
                                                    font.family: root.uiFont
                                                    font.pixelSize: 10
                                                    font.bold: root.profile === modelData.id
                                                }

                                                HoverHandler { cursorShape: Qt.PointingHandCursor }
                                                TapHandler { onTapped: root.setProfile(modelData.id) }
                                            }
                                        }
                                    }
                                }
                            }

                            // toggles
                            Grid {
                                width: parent.width
                                columns: 2
                                spacing: 10

                                HosToggle {
                                    width: (parent.width - 10) / 2
                                    icon: "\uf1eb"
                                    label: root.t("wifi")
                                    sub: root.wifiOn
                                         ? (root.wifiSsid.length > 0 ? root.wifiSsid : root.t("connected"))
                                         : root.t("off")
                                    active: root.wifiOn
                                    onActivated: root.toggleWifi()
                                }

                                HosToggle {
                                    width: (parent.width - 10) / 2
                                    icon: "\uf293"
                                    label: root.t("bluetooth")
                                    sub: root.btOn ? root.t("on") : root.t("off")
                                    active: root.btOn
                                    onActivated: root.toggleBluetooth()
                                }

                                HosToggle {
                                    width: (parent.width - 10) / 2
                                    icon: "\uf130"
                                    label: root.t("microphone")
                                    sub: root.micMuted ? root.t("off") : (root.micVolume + "%")
                                    active: !root.micMuted
                                    onActivated: root.toggleMic()
                                }

                                HosToggle {
                                    width: (parent.width - 10) / 2
                                    icon: "\uf0f3"
                                    label: root.t("dnd")
                                    sub: root.dnd ? root.t("on") : root.t("off")
                                    active: root.dnd
                                    onActivated: root.toggleDnd()
                                }

                                HosToggle {
                                    width: (parent.width - 10) / 2
                                    icon: "\uf186"
                                    label: root.t("night")
                                    sub: root.nightLightOn ? root.t("on") : root.t("off")
                                    active: root.nightLightOn
                                    onActivated: root.toggleNightLight()
                                }

                                HosToggle {
                                    width: (parent.width - 10) / 2
                                    icon: "\uf017"
                                    label: root.t("awake")
                                    sub: root.keepAwake ? root.t("on") : root.t("off")
                                    active: root.keepAwake
                                    onActivated: root.keepAwake = !root.keepAwake
                                }
                            }

                            // sliders
                            Rectangle {
                                width: parent.width
                                radius: 22
                                height: 112
                                color: root.alpha(root.theme.surface, 0.8)
                                border.width: 1
                                border.color: root.alpha(root.theme.outline, 0.12)

                                Column {
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 4

                                    HosSlider {
                                        width: parent.width
                                        icon: root.volumeMuted ? "\uf026" : "\uf028"
                                        label: root.t("volume")
                                        value: root.volumePercent
                                        onMoved: value => root.setVolume(value)
                                    }

                                    HosSlider {
                                        width: parent.width
                                        icon: "\uf185"
                                        label: root.t("brightness")
                                        value: root.brightness
                                        onMoved: value => root.setBrightness(value)
                                    }
                                }
                            }

                            // media
                            Rectangle {
                                width: parent.width
                                height: root.mediaPlayer ? 92 : 58
                                radius: 22
                                color: root.alpha(root.theme.surface, 0.8)
                                border.width: 1
                                border.color: root.alpha(root.theme.accent, 0.16)
                                clip: true

                                Image {
                                    anchors.fill: parent
                                    visible: root.mediaArt !== ""
                                    source: root.mediaArt
                                    fillMode: Image.PreserveAspectCrop
                                    opacity: 0.12
                                    asynchronous: true
                                }

                                Rectangle {
                                    visible: !root.mediaPlayer
                                    anchors.fill: parent
                                    color: "transparent"

                                    Text {
                                        anchors.centerIn: parent
                                        text: root.t("noMedia")
                                        color: root.alpha(root.theme.subtext, 0.7)
                                        font.family: root.uiFont
                                        font.pixelSize: 10
                                    }
                                }

                                Item {
                                    visible: root.mediaPlayer !== null
                                    anchors.fill: parent
                                    anchors.margins: 12

                                    Rectangle {
                                        id: mediaArt
                                        anchors.left: parent.left
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 56
                                        height: 56
                                        radius: 14
                                        color: root.alpha(root.theme.surfaceHigh, 0.9)
                                        clip: true

                                        Image {
                                            anchors.fill: parent
                                            visible: root.mediaArt !== ""
                                            source: root.mediaArt
                                            fillMode: Image.PreserveAspectCrop
                                            asynchronous: true
                                        }

                                        Text {
                                            anchors.centerIn: parent
                                            visible: root.mediaArt === ""
                                            text: "\uf001"
                                            color: root.theme.accent
                                            font.family: root.iconFont
                                            font.pixelSize: 18
                                        }
                                    }

                                    Column {
                                        anchors.left: mediaArt.right
                                        anchors.leftMargin: 10
                                        anchors.right: mediaButtons.left
                                        anchors.rightMargin: 8
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 3

                                        Text {
                                            width: parent.width
                                            text: root.mediaPlayer ? (root.mediaPlayer.trackTitle || "") : ""
                                            color: root.theme.text
                                            font.family: root.uiFont
                                            font.pixelSize: 11
                                            font.bold: true
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            width: parent.width
                                            text: root.mediaPlayer
                                                  ? (root.mediaPlayer.trackArtist || root.mediaPlayer.identity || "")
                                                  : ""
                                            color: root.alpha(root.theme.subtext, 0.8)
                                            font.family: root.uiFont
                                            font.pixelSize: 9
                                            elide: Text.ElideRight
                                        }

                                        Rectangle {
                                            width: parent.width
                                            height: 3
                                            radius: 2
                                            color: root.alpha(root.theme.surfaceHigh, 0.9)

                                            Rectangle {
                                                width: parent.width * root.mediaProgress
                                                height: parent.height
                                                radius: 2
                                                color: root.theme.accent
                                            }
                                        }
                                    }

                                    Row {
                                        id: mediaButtons
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 4

                                        HosIconButton {
                                            icon: "\uf048"
                                            onActivated: if (root.mediaPlayer && root.mediaPlayer.canGoPrevious)
                                                             root.mediaPlayer.previous()
                                        }

                                        HosIconButton {
                                            icon: root.mediaPlayer && root.mediaPlayer.isPlaying
                                                  ? "\uf04c" : "\uf04b"
                                            active: true
                                            onActivated: if (root.mediaPlayer)
                                                             root.mediaPlayer.togglePlaying()
                                        }

                                        HosIconButton {
                                            icon: "\uf051"
                                            onActivated: if (root.mediaPlayer && root.mediaPlayer.canGoNext)
                                                             root.mediaPlayer.next()
                                        }
                                    }
                                }
                            }

                            // acciones
                            RowLayout {
                                width: parent.width
                                spacing: 8

                                Repeater {
                                    model: [
                                        { label: root.t("lock"), icon: "\uf023",
                                          action: root.home + "/.config/hypr/scripts/lock.sh" },
                                        { label: root.t("suspend"), icon: "\uf186",
                                          action: "systemctl suspend" },
                                        { label: root.t("logout"), icon: "\uf08b",
                                          action: "wlogout --protocol layer-shell -l " + root.home
                                                  + "/.config/hypr/wlogout/layout -C " + root.home
                                                  + "/.config/hypr/wlogout/style.css -b 5" }
                                    ]

                                    delegate: Rectangle {
                                        required property var modelData
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 40
                                        radius: 14
                                        color: actionHover.hovered ? root.alpha(root.theme.accent, 0.18)
                                                                   : root.alpha(root.theme.surface, 0.7)
                                        border.width: 1
                                        border.color: root.alpha(root.theme.outline, 0.12)

                                        Row {
                                            anchors.centerIn: parent
                                            spacing: 7

                                            Text {
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: modelData.icon
                                                color: root.alpha(root.theme.accent, 0.9)
                                                font.family: root.iconFont
                                                font.pixelSize: 11
                                            }

                                            Text {
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: modelData.label
                                                color: root.alpha(root.theme.text, 0.9)
                                                font.family: root.uiFont
                                                font.pixelSize: 9
                                                font.bold: true
                                            }
                                        }

                                        HoverHandler { id: actionHover; cursorShape: Qt.PointingHandCursor }
                                        TapHandler {
                                            onTapped: {
                                                Quickshell.execDetached(["sh", "-c", modelData.action])
                                                root.ccOpen = false
                                            }
                                        }
                                    }
                                }
                            }

                            Text {
                                width: parent.width
                                text: root.t("battery") + ": " + root.batteryLevel + "% · "
                                      + root.batteryStateLabel()
                                color: root.alpha(root.theme.subtext, 0.7)
                                font.family: root.uiFont
                                font.pixelSize: 9
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }
                    }
                }
            }
        }
    }

    // ------------------------------------------------------- wallpapers
    Variants {
        model: Quickshell.screens

        delegate: PanelWindow {
            id: wpWindow
            required property var modelData

            screen: modelData
            visible: root.wpOpen && root.wpMonitor === modelData.name
            color: "transparent"

            anchors {
                top: true
                left: true
                right: true
                bottom: true
            }

            WlrLayershell.namespace: "quickshell-hyperlight-wallpapers"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: (root.wpOpen && root.wpMonitor === modelData.name)
                                         ? WlrKeyboardFocus.Exclusive
                                         : WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore

            Rectangle {
                anchors.fill: parent
                color: root.alpha("#000000", 0.5)

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.wpOpen = false
                }
            }

            Rectangle {
                anchors.centerIn: parent
                width: Math.min(820, parent.width - 80)
                height: Math.min(600, parent.height - 80)
                radius: 30
                color: root.alpha(root.theme.bg, 0.97)
                border.width: 1
                border.color: root.alpha(root.theme.accent, 0.28)

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.AllButtons
                    onWheel: wheel => wheel.accepted = true
                }

                FocusScope {
                    anchors.fill: parent
                    focus: root.wpOpen
                    Keys.onEscapePressed: root.wpOpen = false

                    Column {
                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 14

                        Item {
                            width: parent.width
                            height: 34

                            Column {
                                anchors.left: parent.left
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 1

                                Text {
                                    text: root.t("wallpaper")
                                    color: root.theme.text
                                    font.family: root.uiFont
                                    font.pixelSize: 18
                                    font.bold: true
                                }

                                Text {
                                    text: root.t("chooseWallpaper")
                                    color: root.alpha(root.theme.subtext, 0.75)
                                    font.family: root.uiFont
                                    font.pixelSize: 10
                                }
                            }

                            Rectangle {
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                width: 26
                                height: 26
                                radius: 13
                                color: wpCloseHover.hovered ? root.alpha(root.theme.accent, 0.2)
                                                            : root.alpha(root.theme.surfaceHigh, 0.7)

                                Text {
                                    anchors.centerIn: parent
                                    text: "\uf00d"
                                    color: root.alpha(root.theme.text, 0.85)
                                    font.family: root.iconFont
                                    font.pixelSize: 10
                                }

                                HoverHandler { id: wpCloseHover; cursorShape: Qt.PointingHandCursor }
                                TapHandler { onTapped: root.wpOpen = false }
                            }
                        }

                        GridView {
                            id: wpGrid
                            width: parent.width
                            height: parent.height - 48
                            cellWidth: Math.floor(width / 4)
                            cellHeight: 164
                            clip: true
                            model: root.wallpapers

                            delegate: Item {
                                required property var modelData
                                width: wpGrid.cellWidth
                                height: wpGrid.cellHeight

                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 6
                                    radius: 20
                                    clip: true
                                    color: root.alpha(root.theme.surfaceHigh, 0.8)
                                    border.width: 1
                                    border.color: wpHover.hovered ? root.alpha(root.theme.accent, 0.55)
                                                                 : root.alpha(root.theme.outline, 0.1)

                                    Image {
                                        anchors.fill: parent
                                        source: modelData.thumb ? "file://" + modelData.thumb : ""
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                        smooth: true
                                    }

                                    Rectangle {
                                        anchors.bottom: parent.bottom
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        height: 30
                                        color: root.alpha(root.theme.bg, 0.78)

                                        Text {
                                            anchors.centerIn: parent
                                            width: parent.width - 12
                                            text: modelData.name
                                            color: root.theme.text
                                            font.family: root.uiFont
                                            font.pixelSize: 9
                                            font.bold: true
                                            elide: Text.ElideRight
                                            horizontalAlignment: Text.AlignHCenter
                                        }
                                    }

                                    HoverHandler { id: wpHover; cursorShape: Qt.PointingHandCursor }
                                    TapHandler { onTapped: root.applyWallpaper(modelData.path) }
                                }
                            }
                        }

                        Text {
                            visible: root.wallpapers.length === 0
                            width: parent.width
                            text: "…"
                            color: root.alpha(root.theme.subtext, 0.7)
                            font.family: root.uiFont
                            font.pixelSize: 12
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }
                }
            }
        }
    }
}
