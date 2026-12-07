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

    property var audioSinks: []
    property var audioSources: []
    property string audioDefaultSink: ""
    property string audioDefaultSource: ""
    property real pendingMicVolume: -1

    property int ccTab: 0
    property int ccMonthOffset: 0
    property string powerMode: "balanced"
    readonly property bool perfMode: root.powerMode === "maximus"

    property var wifiNetworks: []
    property var wifiSaved: []
    property string wifiIp: ""
    property string wifiActiveName: ""
    property string wifiPasswordFor: ""
    property string wifiError: ""
    property bool wifiConnecting: false
    property string wifiIface: ""

    property string batteryStateRaw: ""
    property string batteryTimeRaw: ""
    property string batteryPowerRaw: ""
    property string batteryHealth: ""
    property string batteryCycles: ""
    property string batteryLimit: ""
    property int cpuTemp: 0
    property int nvmeTemp: 0
    property int wifiTemp: 0
    property int fanRpm: 0
    property string pendingSession: ""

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
    property string accentAutoColor: ""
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
            randomWallpaper: "Fondo aleatorio",
            changeWallpaper: "Cambiar fondo",
            lock: "Bloquear",
            suspend: "Suspender",
            logout: "Salir",
            shot: "Captura",
            charging: "Cargando",
            full: "Completa",
            discharging: "Descargando",
            connected: "Conectado",
            disconnected: "Sin conexión",
            on: "Activado",
            off: "Desactivado",
            "tab.general": "General",
            "tab.energy": "Energía",
            "tab.system": "Sistema",
            "accent.title": "Acento",
            "accent.auto": "Automático",
            "accent.manual": "Manual",
            "accent.autoHint": "Automático desde el wallpaper",
            "lang.kbTitle": "Idioma del teclado",
            "lang.uiTitle": "Idioma de la interfaz",
            "lang.english": "English",
            "lang.spanish": "Español",
            "cal.today": "hoy",
            "energy.title": "Energía",
            "energy.hint": "Maximus Gaming apaga los efectos visuales y el visualizador para dejar toda la máquina al juego. Al salir se restauran los efectos.",
            "energy.saver": "Ahorro de energía",
            "energy.saverHint": "Máximo ahorro",
            "energy.balanced": "Equilibrado",
            "energy.balancedHint": "Uso diario",
            "energy.performance": "Rendimiento",
            "energy.performanceHint": "Más potencia",
            "energy.maximus": "Maximus Gaming",
            "energy.maximusHint": "Rendimiento bruto",
            "sys.network": "Red",
            "sys.wifi": "Wi-Fi",
            "sys.refresh": "Actualizar",
            "sys.connect": "Conectar",
            "sys.disconnect": "Desconectar",
            "sys.password": "Contraseña",
            "sys.cancel": "Cancelar",
            "sys.ip": "IP",
            "sys.noNetworks": "No hay redes",
            "sys.wifiError": "No se pudo conectar",
            "sys.output": "Salida",
            "sys.input": "Entrada",
            "sys.mic": "Micrófono",
            "sys.micMuted": "Micrófono silenciado",
            "sys.noOutputs": "No hay salidas",
            "sys.noInputs": "No hay entradas",
            "sys.battery": "Batería",
            "sys.timeLeft": "Tiempo restante",
            "sys.timeFull": "Tiempo para completar",
            "sys.powerDraw": "Consumo",
            "sys.health": "Salud",
            "sys.cycles": "Ciclos",
            "sys.chargeLimit": "Límite de carga",
            "sys.charging": "Cargando",
            "sys.discharging": "Descargando",
            "sys.full": "Completa",
            "sys.unknown": "—",
            "sys.thermal": "Térmica",
            "sys.cpuTemp": "CPU",
            "sys.nvmeTemp": "NVMe",
            "sys.wifiTemp": "Wi-Fi",
            "sys.fan": "Ventilador",
            "sys.readOnly": "Solo lectura",
            "sys.nightLight": "Luz nocturna",
            "sys.nightOff": "Apagada",
            "sys.nightOn": "Encendida",
            "sys.nightTemp": "Temperatura",
            "sys.session": "Sesión",
            "sys.lock": "Bloquear",
            "sys.suspend": "Suspender",
            "sys.reboot": "Reiniciar",
            "sys.shutdown": "Apagar",
            "sys.confirm": "¿Seguro?",
            "sys.sessionHint": "Pulsa otra vez para confirmar",
            "sys.disconnected": "Sin conexión",
            "sys.pending": "En espera",
            "sys.empty": "Vacía",
            "sys.nightHint": "Reduce la luz azul por la noche",
            "sys.rpm": "RPM",
            "sys.noBattery": "Sin batería",
            "audio.title": "Audio",
            "audio.noOutputs": "No hay dispositivos de salida",
            "audio.noInputs": "No hay dispositivos de entrada",
            "audio.analogStereo": "estéreo"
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
            randomWallpaper: "Random wallpaper",
            changeWallpaper: "Change wallpaper",
            lock: "Lock",
            suspend: "Suspend",
            logout: "Log out",
            shot: "Screenshot",
            charging: "Charging",
            full: "Full",
            discharging: "Discharging",
            connected: "Connected",
            disconnected: "Disconnected",
            on: "On",
            off: "Off",
            "tab.general": "General",
            "tab.energy": "Energy",
            "tab.system": "System",
            "accent.title": "Accent",
            "accent.auto": "Automatic",
            "accent.manual": "Manual",
            "accent.autoHint": "Automatic from wallpaper",
            "lang.kbTitle": "Keyboard language",
            "lang.uiTitle": "Interface language",
            "lang.english": "English",
            "lang.spanish": "Español",
            "cal.today": "today",
            "energy.title": "Energy",
            "energy.hint": "Maximus Gaming turns off visual effects and the visualizer so the whole machine is available to the game. Effects come back when you leave it.",
            "energy.saver": "Power Saver",
            "energy.saverHint": "Maximum savings",
            "energy.balanced": "Power Balanced",
            "energy.balancedHint": "Everyday use",
            "energy.performance": "Power Performance",
            "energy.performanceHint": "More power",
            "energy.maximus": "Maximus Gaming",
            "energy.maximusHint": "Raw performance",
            "sys.network": "Network",
            "sys.wifi": "Wi-Fi",
            "sys.refresh": "Refresh",
            "sys.connect": "Connect",
            "sys.disconnect": "Disconnect",
            "sys.password": "Password",
            "sys.cancel": "Cancel",
            "sys.ip": "IP",
            "sys.noNetworks": "No networks",
            "sys.wifiError": "Could not connect",
            "sys.output": "Output",
            "sys.input": "Input",
            "sys.mic": "Microphone",
            "sys.micMuted": "Microphone muted",
            "sys.noOutputs": "No outputs",
            "sys.noInputs": "No inputs",
            "sys.battery": "Battery",
            "sys.timeLeft": "Time left",
            "sys.timeFull": "Time to full",
            "sys.powerDraw": "Power draw",
            "sys.health": "Health",
            "sys.cycles": "Cycles",
            "sys.chargeLimit": "Charge limit",
            "sys.charging": "Charging",
            "sys.discharging": "Discharging",
            "sys.full": "Full",
            "sys.unknown": "—",
            "sys.thermal": "Thermals",
            "sys.cpuTemp": "CPU",
            "sys.nvmeTemp": "NVMe",
            "sys.wifiTemp": "Wi-Fi",
            "sys.fan": "Fan",
            "sys.readOnly": "Read-only",
            "sys.nightLight": "Night light",
            "sys.nightOff": "Off",
            "sys.nightOn": "On",
            "sys.nightTemp": "Temperature",
            "sys.session": "Session",
            "sys.lock": "Lock",
            "sys.suspend": "Suspend",
            "sys.reboot": "Reboot",
            "sys.shutdown": "Shut down",
            "sys.confirm": "Are you sure?",
            "sys.sessionHint": "Press again to confirm",
            "sys.disconnected": "Disconnected",
            "sys.pending": "Pending",
            "sys.empty": "Empty",
            "sys.nightHint": "Cuts blue light at night",
            "sys.rpm": "RPM",
            "sys.noBattery": "No battery",
            "audio.title": "Audio",
            "audio.noOutputs": "No output devices",
            "audio.noInputs": "No input devices",
            "audio.analogStereo": "analog stereo"
        }
    })

    readonly property var uiWeekdays: root.uiLanguage === "en"
        ? ["M", "T", "W", "T", "F", "S", "S"]
        : ["L", "M", "X", "J", "V", "S", "D"]

    readonly property var uiMonthNames: root.uiLanguage === "en"
        ? ["January", "February", "March", "April", "May", "June",
           "July", "August", "September", "October", "November", "December"]
        : ["enero", "febrero", "marzo", "abril", "mayo", "junio",
           "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre"]

    readonly property var accentPresets: [
        "#f5bde6", "#cba6f7", "#89b4fa", "#94e2d5",
        "#a6e3a1", "#f9e2af", "#f38ba8"
    ]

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
        switch (root.batteryStateRaw) {
        case "charging":
            return root.t("sys.charging")
        case "fully-charged":
            return root.t("sys.full")
        case "discharging":
            return root.t("sys.discharging")
        case "pending-charge":
        case "pending-discharge":
            return root.t("sys.pending")
        case "empty":
            return root.t("sys.empty")
        }
        if (root.batteryStateRaw !== "")
            return root.batteryStateRaw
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

    // ------------------------------------------------------- acento manual
    function setAccent(hex) {
        root.applyAccent(hex, "manual")
    }

    function useAutoAccent() {
        root.accentMode = "auto"
        if (!accentProc.running)
            accentProc.running = true
    }

    // ------------------------------------------------------ teclado / idioma
    function setKeyboardLayout(index) {
        root.keyboardLayoutIndex = index
        kbSetProc.command = ["hyprctl", "switchxkblayout", "all", String(index)]
        kbSetProc.running = true
        hyprStateFile.setText(root.hyprStateText(root.theme.accent,
                                                 root.theme.accentSoft, index))
    }

    function setUiLanguage(lang) {
        if (lang !== "en" && lang !== "es")
            return
        root.uiLanguage = lang
        root.uiLanguageInitialized = true
        let s = {}
        try {
            s = JSON.parse(settingsFile.text())
        } catch (e) {
            s = {}
        }
        s.uiLanguage = lang
        settingsFile.setText(JSON.stringify(s, null, 4) + "\n")
    }

    // ------------------------------------------------------- wallpaper
    function randomWallpaper() {
        const mon = root.wpMonitor.length > 0
                    ? root.wpMonitor
                    : (Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "")
        root.wpMonitor = mon
        if (root.wallpapers.length === 0) {
            if (!wpListProc.running)
                wpListProc.running = true
            return
        }
        const pick = root.wallpapers[Math.floor(Math.random() * root.wallpapers.length)]
        root.applyWallpaper(pick.path)
    }

    // ------------------------------------------------------------- sistema
    function refreshSystem() {
        root.refreshWifi()
        root.refreshBattery()
        root.refreshThermal()
        root.refreshMic()
        root.refreshAudio()
    }

    // --------------------------------------------------------------- red
    function refreshWifi() {
        if (!wifiListProc.running)
            wifiListProc.running = true
        if (!wifiIpProc.running)
            wifiIpProc.running = true
    }

    function splitNmcli(line) {
        const out = []
        let cur = ""
        for (let i = 0; i < line.length; i++) {
            const ch = line.charAt(i)
            if (ch === "\\" && i + 1 < line.length) {
                cur += line.charAt(i + 1)
                i++
            } else if (ch === ":") {
                out.push(cur)
                cur = ""
            } else {
                cur += ch
            }
        }
        out.push(cur)
        return out
    }

    function parseWifi(text) {
        const nets = []
        const saved = []
        let iface = ""
        let section = ""
        const lines = String(text || "").split("\n")
        for (let i = 0; i < lines.length; i++) {
            const line = lines[i]
            if (line === "--WIFI--") {
                section = "wifi"
                continue
            }
            if (line === "--SAVED--") {
                section = "saved"
                continue
            }
            if (line === "--IFACE--") {
                section = "iface"
                continue
            }
            if (line.length === 0 || line.charAt(line.length - 1) === "\r")
                continue
            if (section === "wifi") {
                const p = root.splitNmcli(line)
                if (p.length < 4)
                    continue
                const ssid = p[1]
                if (ssid.length === 0)
                    continue
                const signal = Number(p[2]) || 0
                const security = p[3]
                const active = p[0].trim() === "*"
                let found = null
                for (let j = 0; j < nets.length; j++) {
                    if (nets[j].ssid === ssid) {
                        found = nets[j]
                        break
                    }
                }
                if (found) {
                    found.signal = Math.max(found.signal, signal)
                    found.active = found.active || active
                    if (found.security === "")
                        found.security = security
                } else {
                    nets.push({ ssid: ssid, signal: signal, security: security,
                                active: active, saved: false })
                }
            } else if (section === "saved") {
                const p = root.splitNmcli(line)
                if (p.length >= 2 && p[1] === "802-11-wireless")
                    saved.push(p[0])
            } else if (section === "iface") {
                iface = line.trim()
            }
        }
        for (let i = 0; i < nets.length; i++)
            nets[i].saved = saved.indexOf(nets[i].ssid) !== -1
        nets.sort((a, b) => (b.active - a.active) || (b.signal - a.signal))
        let activeName = ""
        for (let i = 0; i < nets.length; i++) {
            if (nets[i].active) {
                activeName = nets[i].ssid
                break
            }
        }
        root.wifiNetworks = nets
        root.wifiSaved = saved
        root.wifiIface = iface
        root.wifiActiveName = activeName
    }

    function parseWifiIp(text) {
        const first = String(text || "").trim().split("\n")[0]
        root.wifiIp = first.length > 0 ? first : ""
    }

    function wifiTap(net) {
        if (!net)
            return
        if (net.active) {
            root.wifiDisconnect()
            return
        }
        if (net.security !== "" && !net.saved) {
            root.wifiPasswordFor = net.ssid
            root.wifiError = ""
            return
        }
        root.wifiConnect(net.ssid, "")
    }

    function wifiConnect(ssid, password) {
        if (!ssid || root.wifiConnecting)
            return
        root.wifiConnecting = true
        root.wifiError = ""
        const args = ["nmcli", "--wait", "30", "device", "wifi", "connect", ssid]
        if (password && password.length > 0)
            args.push("password", password)
        wifiConnectProc.command = args
        wifiConnectProc.running = true
    }

    function wifiDisconnect() {
        if (root.wifiIface === "")
            return
        wifiDisconnectProc.command = ["nmcli", "device", "disconnect", root.wifiIface]
        wifiDisconnectProc.running = true
    }

    function wifiForget(ssid) {
        if (!ssid)
            return
        wifiForgetProc.command = ["nmcli", "connection", "delete", ssid]
        wifiForgetProc.running = true
    }

    // ------------------------------------------------------------- batería
    function refreshBattery() {
        if (!batteryInfoProc.running)
            batteryInfoProc.running = true
    }

    function parseBattery(text) {
        const lines = String(text || "").split("\n")
        for (let i = 0; i < lines.length; i++) {
            const m = /^\s*([a-zA-Z][a-zA-Z -]+):\s+(.+?)\s*$/.exec(lines[i])
            if (!m)
                continue
            const key = m[1].trim()
            const val = m[2].trim()
            if (key === "state")
                root.batteryStateRaw = val
            else if (key === "time to empty" || key === "time to full")
                root.batteryTimeRaw = val.replace(" hours", " h")
                                          .replace(" hour", " h")
                                          .replace(" minutes", " min")
                                          .replace(" minute", " min")
            else if (key === "energy-rate") {
                const watts = parseFloat(val)
                root.batteryPowerRaw = isNaN(watts) ? val : watts.toFixed(1) + " W"
            } else if (key === "capacity") {
                const health = parseFloat(val)
                root.batteryHealth = isNaN(health) ? val : health.toFixed(1) + "%"
            } else if (key === "charge-cycles")
                root.batteryCycles = val
            else if (key === "charge-end-threshold")
                root.batteryLimit = val
        }
    }

    // ------------------------------------------------------------- térmica
    function refreshThermal() {
        if (!thermalProc.running)
            thermalProc.running = true
    }

    function parseThermal(text) {
        let data = null
        try {
            data = JSON.parse(text)
        } catch (e) {
            return
        }
        if (!data || typeof data !== "object")
            return
        const cpu = data["coretemp-isa-0000"]
            && data["coretemp-isa-0000"]["Package id 0"]
            && data["coretemp-isa-0000"]["Package id 0"].temp1_input
        const nvme = data["nvme-pci-2b00"]
            && data["nvme-pci-2b00"].Composite
            && data["nvme-pci-2b00"].Composite.temp1_input
        const wifi = data["iwlwifi_1-virtual-0"]
            && data["iwlwifi_1-virtual-0"].temp1
            && data["iwlwifi_1-virtual-0"].temp1.temp1_input
        const fan = data["dell_smm-virtual-0"]
            && data["dell_smm-virtual-0"].fan1
            && data["dell_smm-virtual-0"].fan1.fan1_input
        if (typeof cpu === "number")
            root.cpuTemp = Math.round(cpu)
        if (typeof nvme === "number")
            root.nvmeTemp = Math.round(nvme)
        if (typeof wifi === "number")
            root.wifiTemp = Math.round(wifi)
        if (typeof fan === "number")
            root.fanRpm = Math.round(fan)
    }

    // --------------------------------------------------------------- audio
    function refreshAudio() {
        if (!audioSinksProc.running)
            audioSinksProc.running = true
        if (!audioSourcesProc.running)
            audioSourcesProc.running = true
        if (!audioDefaultsProc.running)
            audioDefaultsProc.running = true
    }

    function setAudioSink(name) {
        if (!name || name === "")
            return
        audioSetSinkProc.command = ["pactl", "set-default-sink", name]
        audioSetSinkProc.running = true
    }

    function setAudioSource(name) {
        if (!name || name === "")
            return
        audioSetSourceProc.command = ["pactl", "set-default-source", name]
        audioSetSourceProc.running = true
    }

    function audioLabel(dev) {
        if (!dev)
            return ""
        let d = String(dev.description || dev.name || "")
        d = d.replace(/^.*?\(HD Audio\)\s*/i, "")
        d = d.replace(/HDMI \/ DisplayPort (\d+) Output \(Stereo\)/i, "HDMI/DP $1")
        d = d.replace(/\s*Output \(Stereo\)/i, "")
        if (root.uiLanguage === "en") {
            d = d.replace(/Analog Stereo/i, "analog stereo")
            d = d.replace(/Headset Mono Microphone/i, "Headset mic")
            d = d.replace(/Digital Microphone/i, "Digital mic")
            d = d.replace(/^Speaker$/i, "Internal speakers")
            d = d.replace(/\s+/g, " ").trim()
            if (d.length > 44)
                d = d.slice(0, 43) + "…"
            return d
        }
        d = d.replace(/Estéreo analógico/i, root.t("audio.analogStereo"))
        d = d.replace(/Headset Mono Microphone/i, "Micrófono de auriculares")
        d = d.replace(/Digital Microphone/i, "Micrófono digital")
        d = d.replace(/^Speaker$/i, "Altavoces internos")
        d = d.replace(/USB Audio Device/i, "USB Audio")
        d = d.replace(/\s+/g, " ").trim()
        if (d.length > 44)
            d = d.slice(0, 43) + "…"
        return d
    }

    function audioIcon(dev, isSink) {
        const d = String((dev && (dev.description || dev.name)) || "").toLowerCase()
        if (isSink) {
            if (d.indexOf("headphone") !== -1 || d.indexOf("headset") !== -1)
                return "\uf025"
            if (d.indexOf("hdmi") !== -1 || d.indexOf("displayport") !== -1)
                return "\uf108"
            if (d.indexOf("usb") !== -1)
                return "\uf287"
            return "\uf028"
        }
        if (d.indexOf("usb") !== -1)
            return "\uf287"
        return "\uf130"
    }

    function audioDefaultLabel(isSink) {
        const list = isSink ? root.audioSinks : root.audioSources
        const name = isSink ? root.audioDefaultSink : root.audioDefaultSource
        for (let i = 0; i < list.length; i++) {
            if (list[i].name === name)
                return root.audioLabel(list[i])
        }
        return name || (isSink ? root.t("audio.noOutputs") : root.t("audio.noInputs"))
    }

    // ------------------------------------------------------------ micrófono
    function refreshMic() {
        if (!micProc.running)
            micProc.running = true
    }

    function parseMic(text) {
        const t = String(text || "").trim()
        const m = /Volume:\s+([0-9.]+)/.exec(t)
        if (m)
            root.micVolume = Math.round(Number(m[1]) * 100)
        root.micMuted = t.indexOf("[MUTED]") !== -1
    }

    function setMicVolume(percent) {
        root.micVolume = Math.round(percent)
        root.pendingMicVolume = Math.round(percent)
    }

    function toggleMicMute() {
        root.toggleMic()
    }

    // -------------------------------------------------------------- energía
    function powerModeLabel() {
        switch (root.powerMode) {
        case "saver":
            return root.t("energy.saver")
        case "performance":
            return root.t("energy.performance")
        case "maximus":
            return root.t("energy.maximus")
        }
        return root.t("energy.balanced")
    }

    function refreshPowerMode() {
        if (!powerGetProc.running)
            powerGetProc.running = true
    }

    function setPowerMode(mode) {
        root.powerMode = mode
        powerSetProc.command = [root.home + "/.local/bin/power-mode", mode]
        powerSetProc.running = true
    }

    // --------------------------------------------------------- luz nocturna
    function setNightLight(on) {
        root.nightLightOn = !!on
        nightLightApplyTimer.restart()
        nightLightSaveTimer.restart()
    }

    function setNightLightTemp(value) {
        root.nightLightTemp = Math.max(3000, Math.min(6500, Math.round(value)))
        if (root.nightLightOn)
            nightLightApplyTimer.restart()
        nightLightSaveTimer.restart()
    }

    // --------------------------------------------------------------- sesión
    function requestSession(action) {
        if (action === "lock" || action === "suspend") {
            root.runSession(action)
            return
        }
        if (root.pendingSession === action) {
            root.pendingSession = ""
            root.runSession(action)
            return
        }
        root.pendingSession = action
        sessionConfirmTimer.restart()
    }

    function runSession(action) {
        const map = {
            lock: ["hyprlock"],
            suspend: ["systemctl", "suspend"],
            reboot: ["systemctl", "reboot"],
            poweroff: ["systemctl", "poweroff"]
        }
        if (!map[action])
            return
        root.pendingSession = ""
        root.sessionProc.command = map[action]
        root.sessionProc.running = true
    }

    // ------------------------------------------------------------ calendario
    function monthLabel(date) {
        return root.uiMonthNames[date.getMonth()] + " " + date.getFullYear()
    }

    function monthCells(date) {
        const first = new Date(date.getFullYear(), date.getMonth(), 1)
        const start = (first.getDay() + 6) % 7
        const days = new Date(date.getFullYear(), date.getMonth() + 1, 0).getDate()
        const cells = []
        for (let i = 0; i < start; i++)
            cells.push(0)
        for (let d = 1; d <= days; d++)
            cells.push(d)
        while (cells.length % 7 !== 0)
            cells.push(0)
        return cells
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
                root.accentAutoColor = c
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

    Process {
        id: kbSetProc
        command: ["true"]
        onExited: if (!kbLayoutProc.running)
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

    Process {
        id: batteryInfoProc
        command: ["bash", "-c",
                  "d=$(upower -e 2>/dev/null | grep -m1 BAT); [ -n \"$d\" ] && upower -i \"$d\""]
        stdout: StdioCollector {
            onStreamFinished: root.parseBattery(this.text)
        }
    }

    Process {
        id: thermalProc
        command: ["sensors", "-j"]
        stdout: StdioCollector {
            onStreamFinished: root.parseThermal(this.text)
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

    Process {
        id: micSetProc
        command: ["wpctl", "set-volume", "@DEFAULT_AUDIO_SOURCE@", "50%"]
        onExited: root.refreshMic()
    }

    Timer {
        id: micVolumeTimer
        interval: 110
        repeat: false
        running: root.pendingMicVolume >= 0
        onTriggered: {
            if (root.pendingMicVolume < 0)
                return
            micSetProc.command = ["bash", "-c",
                "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ 0; "
                + "wpctl set-volume -l 1 @DEFAULT_AUDIO_SOURCE@ "
                + root.pendingMicVolume + "%"]
            micSetProc.running = true
            root.micMuted = false
            root.pendingMicVolume = -1
        }
    }

    // ------------------------------------------------ selector de audio
    Process {
        id: audioSinksProc
        command: ["pactl", "-f", "json", "list", "sinks"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const list = JSON.parse(this.text)
                    if (Array.isArray(list))
                        root.audioSinks = list
                } catch (e) {
                    console.warn("audio sinks:", e)
                }
            }
        }
    }

    Process {
        id: audioSourcesProc
        command: ["pactl", "-f", "json", "list", "sources"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const list = JSON.parse(this.text)
                    if (Array.isArray(list))
                        root.audioSources = list.filter(s => !String(s.name || "").endsWith(".monitor"))
                } catch (e) {
                    console.warn("audio sources:", e)
                }
            }
        }
    }

    Process {
        id: audioDefaultsProc
        command: ["bash", "-c", "pactl get-default-sink; pactl get-default-source"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.split("\n")
                root.audioDefaultSink = (lines[0] || "").trim()
                root.audioDefaultSource = (lines[1] || "").trim()
            }
        }
    }

    Process {
        id: audioSetSinkProc
        command: ["pactl", "set-default-sink", ""]
        onExited: {
            root.refreshAudio()
            if (!volumeProc.running)
                volumeProc.running = true
        }
    }

    Process {
        id: audioSetSourceProc
        command: ["pactl", "set-default-source", ""]
        onExited: {
            root.refreshAudio()
            root.refreshMic()
        }
    }

    Component.onCompleted: root.refreshAudio()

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

    Process {
        id: wifiListProc
        command: ["bash", "-c",
                  "echo '--WIFI--'; nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY dev wifi list --rescan no 2>/dev/null; "
                  + "echo '--SAVED--'; nmcli -t -f NAME,TYPE connection show 2>/dev/null; "
                  + "echo '--IFACE--'; nmcli -t -f DEVICE,TYPE device status 2>/dev/null | awk -F: '$2==\"wifi\" {print $1; exit}'"]
        stdout: StdioCollector {
            onStreamFinished: root.parseWifi(this.text)
        }
    }

    Process {
        id: wifiIpProc
        command: ["bash", "-c",
                  "ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i==\"src\") {print $(i+1); exit}}'"]
        stdout: StdioCollector {
            onStreamFinished: root.parseWifiIp(this.text)
        }
    }

    Process {
        id: wifiConnectProc
        command: ["nmcli", "--wait", "30", "device", "wifi", "connect", ""]
        onExited: {
            root.wifiConnecting = false
            if (exitCode !== 0) {
                root.wifiError = root.t("sys.wifiError")
                root.wifiPasswordFor = ""
            }
            root.refreshWifi()
        }
    }

    Process {
        id: wifiDisconnectProc
        command: ["nmcli", "device", "disconnect", ""]
        onExited: root.refreshWifi()
    }

    Process {
        id: wifiForgetProc
        command: ["nmcli", "connection", "delete", ""]
        onExited: root.refreshWifi()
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

    // -------------------------------------------------------------- energía
    Process {
        id: powerSetProc
        onExited: root.refreshPowerMode()
    }

    Process {
        id: powerGetProc
        command: [root.home + "/.local/bin/power-mode", "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                const mode = this.text.trim()
                if (mode.length > 0)
                    root.powerMode = mode
            }
        }
    }

    Timer {
        id: powerRefreshTimer
        interval: 3000
        running: root.ccOpen && root.ccTab === 1
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refreshPowerMode()
    }

    Timer {
        interval: 1200
        running: true
        repeat: false
        onTriggered: root.refreshPowerMode()
    }

    // --------------------------------------------------------------- sesión
    Process {
        id: sessionProc
        onExited: root.ccOpen = false
    }

    Timer {
        id: sessionConfirmTimer
        interval: 3500
        repeat: false
        onTriggered: root.pendingSession = ""
    }

    Timer {
        id: systemRefreshTimer
        interval: 3000
        running: root.ccOpen && root.ccTab === 2
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refreshSystem()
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
        function layout(i: int): void { root.setKeyboardLayout(i) }
        function tab(i: int): void {
            root.ccTab = (i === 2) ? 2 : ((i === 1) ? 1 : 0)
        }
        function power(mode: string): void { root.setPowerMode(mode) }
        function micmute(): void { root.toggleMicMute() }
        function accent(hex: string): void { root.setAccent(hex) }
        function uilang(lang: string): void { root.setUiLanguage(lang) }
        function wallpaper(): void { root.toggleWallpapers() }
        function wallclose(): void { root.wpOpen = false }
        function wallset(path: string): void { root.applyWallpaper(path) }
        function wallrandom(): void { root.randomWallpaper() }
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
        property string suffix: "%"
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
            text: Math.round(slider.value) + slider.suffix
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

                            // pestañas
                            Row {
                                width: parent.width
                                spacing: 8

                                Repeater {
                                    model: [
                                        { label: root.t("tab.general"), index: 0 },
                                        { label: root.t("tab.energy"), index: 1 },
                                        { label: root.t("tab.system"), index: 2 }
                                    ]

                                    delegate: Rectangle {
                                        required property var modelData

                                        readonly property bool selected: root.ccTab === modelData.index

                                        width: (parent.width - 16) / 3
                                        height: 32
                                        radius: 12
                                        color: selected ? root.alpha(root.theme.accent, 0.16)
                                                        : root.alpha(root.theme.surface, 0.6)
                                        border.width: 1
                                        border.color: selected ? root.alpha(root.theme.accent, 0.55)
                                                               : root.alpha(root.theme.outline, 0.14)

                                        Text {
                                            anchors.centerIn: parent
                                            text: modelData.label
                                            color: parent.selected ? root.theme.accent
                                                                   : root.alpha(root.theme.text, 0.85)
                                            font.family: root.uiFont
                                            font.pixelSize: 10
                                            font.bold: parent.selected
                                        }

                                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                                        TapHandler { onTapped: root.ccTab = modelData.index }
                                    }
                                }
                            }

                            // ===================================== GENERAL
                            Column {
                                visible: root.ccTab === 0
                                width: parent.width
                                spacing: 12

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
                                    height: 124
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

                                // acento
                                Rectangle {
                                    width: parent.width
                                    height: 122
                                    radius: 22
                                    color: root.alpha(root.theme.surface, 0.8)
                                    border.width: 1
                                    border.color: root.alpha(root.theme.outline, 0.12)

                                    Column {
                                        anchors.fill: parent
                                        anchors.margins: 14
                                        spacing: 8

                                        Item {
                                            width: parent.width
                                            height: 14

                                            Text {
                                                anchors.left: parent.left
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: root.t("accent.title")
                                                color: root.alpha(root.theme.subtext, 0.9)
                                                font.family: root.uiFont
                                                font.pixelSize: 9
                                                font.bold: true
                                            }

                                            Text {
                                                anchors.right: parent.right
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: root.accentMode === "auto"
                                                      ? root.t("accent.auto")
                                                      : root.t("accent.manual")
                                                color: root.alpha(root.theme.subtext, 0.7)
                                                font.family: root.uiFont
                                                font.pixelSize: 9
                                            }
                                        }

                                        Row {
                                            width: parent.width
                                            spacing: 8

                                            Repeater {
                                                model: root.accentPresets

                                                delegate: Rectangle {
                                                    required property string modelData

                                                    readonly property bool selected: root.accentMode === "manual"
                                                                                    && root.theme.accent.toLowerCase() === modelData.toLowerCase()

                                                    width: 26
                                                    height: 26
                                                    radius: 13
                                                    color: modelData
                                                    border.width: selected ? 2 : 1
                                                    border.color: selected ? root.theme.text
                                                                           : root.alpha(root.theme.outline, 0.4)

                                                    Text {
                                                        anchors.centerIn: parent
                                                        visible: parent.selected
                                                        text: "\uf00c"
                                                        color: root.theme.bg
                                                        font.family: root.iconFont
                                                        font.pixelSize: 8
                                                        font.bold: true
                                                    }

                                                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                                                    TapHandler { onTapped: root.setAccent(modelData) }
                                                }
                                            }
                                        }

                                        Rectangle {
                                            width: parent.width
                                            height: 30
                                            radius: 12
                                            color: root.accentMode === "auto"
                                                   ? root.alpha(root.accentAutoColor !== "" ? root.accentAutoColor
                                                                                           : root.theme.accent, 0.16)
                                                   : root.alpha(root.theme.bg, 0.6)
                                            border.width: 1
                                            border.color: root.accentMode === "auto"
                                                          ? root.alpha(root.accentAutoColor !== "" ? root.accentAutoColor
                                                                                                  : root.theme.accent, 0.5)
                                                          : root.alpha(root.theme.outline, 0.14)

                                            Row {
                                                anchors.centerIn: parent
                                                spacing: 8

                                                Text {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    text: "\uf043"
                                                    color: root.accentMode === "auto" ? root.theme.accent
                                                                                      : root.alpha(root.theme.subtext, 0.8)
                                                    font.family: root.iconFont
                                                    font.pixelSize: 10
                                                }

                                                Text {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    text: root.t("accent.autoHint")
                                                    color: root.accentMode === "auto" ? root.theme.text
                                                                                      : root.alpha(root.theme.text, 0.85)
                                                    font.family: root.uiFont
                                                    font.pixelSize: 9
                                                }

                                                Rectangle {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    visible: root.accentAutoColor !== ""
                                                    width: 11
                                                    height: 11
                                                    radius: 6
                                                    color: root.accentAutoColor
                                                    border.width: 1
                                                    border.color: root.alpha(root.theme.text, 0.5)
                                                }
                                            }

                                            HoverHandler { cursorShape: Qt.PointingHandCursor }
                                            TapHandler { onTapped: root.useAutoAccent() }
                                        }
                                    }
                                }

                                // fondo
                                Rectangle {
                                    width: parent.width
                                    height: 92
                                    radius: 22
                                    color: root.alpha(root.theme.surface, 0.8)
                                    border.width: 1
                                    border.color: root.alpha(root.theme.outline, 0.12)

                                    Column {
                                        anchors.fill: parent
                                        anchors.margins: 14
                                        spacing: 8

                                        Text {
                                            text: root.t("wallpaper")
                                            color: root.alpha(root.theme.subtext, 0.9)
                                            font.family: root.uiFont
                                            font.pixelSize: 9
                                            font.bold: true
                                        }

                                        RowLayout {
                                            width: parent.width
                                            spacing: 8

                                            Rectangle {
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: 34
                                                radius: 12
                                                color: wpChangeHover.hovered ? root.alpha(root.theme.accent, 0.16)
                                                                             : root.alpha(root.theme.bg, 0.6)
                                                border.width: 1
                                                border.color: root.alpha(root.theme.outline, 0.14)

                                                Row {
                                                    anchors.centerIn: parent
                                                    spacing: 7

                                                    Text {
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        text: "\uf03e"
                                                        color: root.theme.accent
                                                        font.family: root.iconFont
                                                        font.pixelSize: 10
                                                    }

                                                    Text {
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        text: root.t("changeWallpaper")
                                                        color: root.alpha(root.theme.text, 0.9)
                                                        font.family: root.uiFont
                                                        font.pixelSize: 9
                                                    }
                                                }

                                                HoverHandler { id: wpChangeHover; cursorShape: Qt.PointingHandCursor }
                                                TapHandler {
                                                    onTapped: {
                                                        root.ccOpen = false
                                                        root.openWallpapers(ccWindow.modelData.name)
                                                    }
                                                }
                                            }

                                            Rectangle {
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: 34
                                                radius: 12
                                                color: wpRandomHover.hovered ? root.alpha(root.theme.accent, 0.16)
                                                                             : root.alpha(root.theme.bg, 0.6)
                                                border.width: 1
                                                border.color: root.alpha(root.theme.outline, 0.14)

                                                Row {
                                                    anchors.centerIn: parent
                                                    spacing: 7

                                                    Text {
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        text: "\uf074"
                                                        color: root.theme.accent
                                                        font.family: root.iconFont
                                                        font.pixelSize: 10
                                                    }

                                                    Text {
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        text: root.t("randomWallpaper")
                                                        color: root.alpha(root.theme.text, 0.9)
                                                        font.family: root.uiFont
                                                        font.pixelSize: 9
                                                    }
                                                }

                                                HoverHandler { id: wpRandomHover; cursorShape: Qt.PointingHandCursor }
                                                TapHandler { onTapped: root.randomWallpaper() }
                                            }
                                        }
                                    }
                                }

                                // idiomas
                                Rectangle {
                                    width: parent.width
                                    height: 142
                                    radius: 22
                                    color: root.alpha(root.theme.surface, 0.8)
                                    border.width: 1
                                    border.color: root.alpha(root.theme.outline, 0.12)

                                    Column {
                                        anchors.fill: parent
                                        anchors.margins: 14
                                        spacing: 8

                                        Item {
                                            width: parent.width
                                            height: 14

                                            Text {
                                                anchors.left: parent.left
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: root.t("lang.kbTitle")
                                                color: root.alpha(root.theme.subtext, 0.9)
                                                font.family: root.uiFont
                                                font.pixelSize: 9
                                                font.bold: true
                                            }

                                            Text {
                                                anchors.right: parent.right
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: root.keyboardLayoutIndex === 1
                                                      ? root.t("lang.spanish")
                                                      : root.t("lang.english")
                                                color: root.alpha(root.theme.subtext, 0.7)
                                                font.family: root.uiFont
                                                font.pixelSize: 9
                                            }
                                        }

                                        RowLayout {
                                            width: parent.width
                                            spacing: 8

                                            Repeater {
                                                model: [
                                                    { label: "English", code: "us" },
                                                    { label: "Español", code: "latam" }
                                                ]

                                                delegate: Rectangle {
                                                    required property var modelData
                                                    required property int index

                                                    readonly property bool selected: root.keyboardLayoutIndex === index

                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 30
                                                    radius: 11
                                                    color: selected ? root.alpha(root.theme.accent, 0.16)
                                                                    : root.alpha(root.theme.bg, 0.6)
                                                    border.width: 1
                                                    border.color: selected ? root.alpha(root.theme.accent, 0.55)
                                                                           : root.alpha(root.theme.outline, 0.14)

                                                    Text {
                                                        anchors.centerIn: parent
                                                        text: modelData.label
                                                        color: parent.selected ? root.theme.accent
                                                                               : root.alpha(root.theme.text, 0.85)
                                                        font.family: root.uiFont
                                                        font.pixelSize: 9
                                                        font.bold: parent.selected
                                                    }

                                                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                                                    TapHandler { onTapped: root.setKeyboardLayout(index) }
                                                }
                                            }
                                        }

                                        Item {
                                            width: parent.width
                                            height: 14

                                            Text {
                                                anchors.left: parent.left
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: root.t("lang.uiTitle")
                                                color: root.alpha(root.theme.subtext, 0.9)
                                                font.family: root.uiFont
                                                font.pixelSize: 9
                                                font.bold: true
                                            }

                                            Text {
                                                anchors.right: parent.right
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: root.uiLanguage === "en"
                                                      ? root.t("lang.english")
                                                      : root.t("lang.spanish")
                                                color: root.alpha(root.theme.subtext, 0.7)
                                                font.family: root.uiFont
                                                font.pixelSize: 9
                                            }
                                        }

                                        RowLayout {
                                            width: parent.width
                                            spacing: 8

                                            Repeater {
                                                model: [
                                                    { label: root.t("lang.english"), code: "en" },
                                                    { label: root.t("lang.spanish"), code: "es" }
                                                ]

                                                delegate: Rectangle {
                                                    required property var modelData

                                                    readonly property bool selected: root.uiLanguage === modelData.code

                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 30
                                                    radius: 11
                                                    color: selected ? root.alpha(root.theme.accent, 0.16)
                                                                    : root.alpha(root.theme.bg, 0.6)
                                                    border.width: 1
                                                    border.color: selected ? root.alpha(root.theme.accent, 0.55)
                                                                           : root.alpha(root.theme.outline, 0.14)

                                                    Text {
                                                        anchors.centerIn: parent
                                                        text: modelData.label
                                                        color: parent.selected ? root.theme.accent
                                                                               : root.alpha(root.theme.text, 0.85)
                                                        font.family: root.uiFont
                                                        font.pixelSize: 9
                                                        font.bold: parent.selected
                                                    }

                                                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                                                    TapHandler { onTapped: root.setUiLanguage(modelData.code) }
                                                }
                                            }
                                        }
                                    }
                                }

                                // calendario
                                Rectangle {
                                    width: parent.width
                                    height: calColumn.implicitHeight + 24
                                    radius: 22
                                    color: root.alpha(root.theme.surface, 0.8)
                                    border.width: 1
                                    border.color: root.alpha(root.theme.outline, 0.12)

                                    Column {
                                        id: calColumn
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.top: parent.top
                                        anchors.margins: 12
                                        spacing: 6

                                        Item {
                                            width: parent.width
                                            height: 24

                                            Text {
                                                anchors.left: parent.left
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: root.monthLabel(new Date(clock.date.getFullYear(),
                                                                               clock.date.getMonth() + root.ccMonthOffset, 1))
                                                color: root.theme.text
                                                font.family: root.uiFont
                                                font.pixelSize: 11
                                                font.bold: true
                                            }

                                            Rectangle {
                                                anchors.right: parent.right
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: 24
                                                height: 24
                                                radius: 9
                                                color: nextMonthHover.hovered ? root.alpha(root.theme.accent, 0.16)
                                                                              : "transparent"

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: "\uf054"
                                                    color: root.alpha(root.theme.subtext, 0.85)
                                                    font.family: root.iconFont
                                                    font.pixelSize: 8
                                                }

                                                HoverHandler { id: nextMonthHover; cursorShape: Qt.PointingHandCursor }
                                                TapHandler { onTapped: root.ccMonthOffset++ }
                                            }

                                            Rectangle {
                                                anchors.right: parent.right
                                                anchors.rightMargin: 28
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: 24
                                                height: 24
                                                radius: 9
                                                color: prevMonthHover.hovered ? root.alpha(root.theme.accent, 0.16)
                                                                              : "transparent"

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: "\uf053"
                                                    color: root.alpha(root.theme.subtext, 0.85)
                                                    font.family: root.iconFont
                                                    font.pixelSize: 8
                                                }

                                                HoverHandler { id: prevMonthHover; cursorShape: Qt.PointingHandCursor }
                                                TapHandler { onTapped: root.ccMonthOffset-- }
                                            }

                                            Rectangle {
                                                anchors.right: parent.right
                                                anchors.rightMargin: 58
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: resetMonthLabel.implicitWidth + 14
                                                height: 18
                                                radius: 9
                                                visible: root.ccMonthOffset !== 0
                                                color: resetMonthHover.hovered ? root.alpha(root.theme.accent, 0.16)
                                                                               : "transparent"

                                                Text {
                                                    id: resetMonthLabel
                                                    anchors.centerIn: parent
                                                    text: root.t("cal.today")
                                                    color: root.theme.accent
                                                    font.family: root.uiFont
                                                    font.pixelSize: 8
                                                }

                                                HoverHandler { id: resetMonthHover; cursorShape: Qt.PointingHandCursor }
                                                TapHandler { onTapped: root.ccMonthOffset = 0 }
                                            }
                                        }

                                        Row {
                                            width: parent.width
                                            spacing: 4

                                            Repeater {
                                                model: root.uiWeekdays

                                                delegate: Text {
                                                    required property var modelData
                                                    required property int index
                                                    width: (calColumn.width - 24) / 7
                                                    text: modelData
                                                    color: index >= 5 ? root.alpha(root.theme.accent, 0.55)
                                                                      : root.alpha(root.theme.subtext, 0.55)
                                                    font.family: root.uiFont
                                                    font.pixelSize: 8
                                                    horizontalAlignment: Text.AlignHCenter
                                                }
                                            }
                                        }

                                        Grid {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            columns: 7
                                            columnSpacing: 4
                                            rowSpacing: 2

                                            Repeater {
                                                model: root.monthCells(new Date(clock.date.getFullYear(),
                                                                                clock.date.getMonth() + root.ccMonthOffset, 1))

                                                delegate: Rectangle {
                                                    required property var modelData
                                                    width: (calColumn.width - 24) / 7
                                                    height: 24
                                                    radius: 12
                                                    color: {
                                                        if (modelData === 0)
                                                            return "transparent"
                                                        if (root.ccMonthOffset === 0 && modelData === clock.date.getDate())
                                                            return root.theme.accent
                                                        return "transparent"
                                                    }

                                                    Text {
                                                        anchors.centerIn: parent
                                                        visible: modelData !== 0
                                                        text: modelData === 0 ? "" : modelData
                                                        color: root.ccMonthOffset === 0 && modelData === clock.date.getDate()
                                                               ? root.theme.bg
                                                               : root.alpha(root.theme.text, 0.85)
                                                        font.family: root.uiFont
                                                        font.pixelSize: 9
                                                        font.bold: root.ccMonthOffset === 0 && modelData === clock.date.getDate()
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }

                                // acciones
                                Grid {
                                    width: parent.width
                                    columns: 2
                                    spacing: 8

                                    Repeater {
                                        model: [
                                            { label: root.t("shot"), icon: "\uf030",
                                              action: "mkdir -p \"$HOME/Imágenes/Capturas\" && hyprshot -m region -o \"$HOME/Imágenes/Capturas\"" },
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
                                            width: (parent.width - 8) / 2
                                            height: 38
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
                            }

                            // ===================================== ENERGÍA
                            Column {
                                visible: root.ccTab === 1
                                width: parent.width
                                spacing: 12

                                Item {
                                    width: parent.width
                                    height: 16

                                    Text {
                                        anchors.left: parent.left
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: root.t("energy.title")
                                        color: root.theme.text
                                        font.family: root.uiFont
                                        font.pixelSize: 11
                                        font.bold: true
                                    }

                                    Text {
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: root.powerModeLabel()
                                        color: root.alpha(root.theme.subtext, 0.7)
                                        font.family: root.uiFont
                                        font.pixelSize: 9
                                    }
                                }

                                Grid {
                                    width: parent.width
                                    columns: 2
                                    spacing: 8

                                    Repeater {
                                        model: [
                                            { mode: "saver", label: "energy.saver",
                                              hint: "energy.saverHint" },
                                            { mode: "balanced", label: "energy.balanced",
                                              hint: "energy.balancedHint" },
                                            { mode: "performance", label: "energy.performance",
                                              hint: "energy.performanceHint" },
                                            { mode: "maximus", label: "energy.maximus",
                                              hint: "energy.maximusHint" }
                                        ]

                                        delegate: Rectangle {
                                            required property var modelData

                                            readonly property bool selected: root.powerMode === modelData.mode

                                            width: (parent.width - 8) / 2
                                            height: 58
                                            radius: 16
                                            color: selected ? root.alpha(root.theme.accent, 0.16)
                                                            : root.alpha(root.theme.surface, 0.7)
                                            border.width: 1
                                            border.color: selected ? root.alpha(root.theme.accent, 0.55)
                                                                   : root.alpha(root.theme.outline, 0.14)

                                            Column {
                                                anchors.left: parent.left
                                                anchors.right: parent.right
                                                anchors.leftMargin: 12
                                                anchors.rightMargin: 24
                                                anchors.verticalCenter: parent.verticalCenter
                                                spacing: 2

                                                Text {
                                                    width: parent.width
                                                    text: root.t(modelData.label)
                                                    color: parent.parent.selected ? root.theme.accent
                                                                                 : root.alpha(root.theme.text, 0.88)
                                                    font.family: root.uiFont
                                                    font.pixelSize: 10
                                                    font.bold: true
                                                    elide: Text.ElideRight
                                                }

                                                Text {
                                                    width: parent.width
                                                    text: root.t(modelData.hint)
                                                    color: root.alpha(root.theme.subtext, 0.75)
                                                    font.family: root.uiFont
                                                    font.pixelSize: 8
                                                    elide: Text.ElideRight
                                                }
                                            }

                                            Text {
                                                anchors.top: parent.top
                                                anchors.right: parent.right
                                                anchors.topMargin: 9
                                                anchors.rightMargin: 9
                                                visible: parent.selected
                                                text: "\uf00c"
                                                color: root.theme.accent
                                                font.family: root.iconFont
                                                font.pixelSize: 9
                                            }

                                            HoverHandler { cursorShape: Qt.PointingHandCursor }
                                            TapHandler { onTapped: root.setPowerMode(modelData.mode) }
                                        }
                                    }
                                }

                                Rectangle {
                                    width: parent.width
                                    height: energyHint.implicitHeight + 24
                                    radius: 18
                                    color: root.alpha(root.theme.surface, 0.6)
                                    border.width: 1
                                    border.color: root.alpha(root.theme.outline, 0.12)

                                    Text {
                                        id: energyHint
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.top: parent.top
                                        anchors.margins: 12
                                        wrapMode: Text.WordWrap
                                        text: root.t("energy.hint")
                                        color: root.alpha(root.theme.subtext, 0.75)
                                        font.family: root.uiFont
                                        font.pixelSize: 9
                                        lineHeight: 1.25
                                    }
                                }
                            }

                            // ===================================== SISTEMA
                            Column {
                                visible: root.ccTab === 2
                                width: parent.width
                                spacing: 12

                                // -------- red
                                Item {
                                    width: parent.width
                                    height: 16

                                    Text {
                                        anchors.left: parent.left
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: root.t("sys.network")
                                        color: root.theme.text
                                        font.family: root.uiFont
                                        font.pixelSize: 11
                                        font.bold: true
                                    }

                                    Text {
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width * 0.58
                                        text: root.wifiOn
                                              ? (root.wifiActiveName !== ""
                                                     ? root.wifiActiveName
                                                     : root.t("sys.disconnected"))
                                              : root.t("off")
                                        color: root.alpha(root.theme.subtext, 0.7)
                                        font.family: root.uiFont
                                        font.pixelSize: 9
                                        horizontalAlignment: Text.AlignRight
                                        elide: Text.ElideRight
                                    }
                                }

                                Rectangle {
                                    width: parent.width
                                    height: wifiColumn.implicitHeight + 20
                                    radius: 18
                                    color: root.alpha(root.theme.surface, 0.7)
                                    border.width: 1
                                    border.color: root.alpha(root.theme.outline, 0.12)

                                    Column {
                                        id: wifiColumn
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.top: parent.top
                                        anchors.margins: 10
                                        spacing: 5

                                        Item {
                                            width: parent.width
                                            height: 16

                                            Text {
                                                anchors.left: parent.left
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: parent.width - 24
                                                text: root.t("sys.ip") + "  "
                                                      + (root.wifiIp !== "" ? root.wifiIp
                                                                            : root.t("sys.unknown"))
                                                color: root.alpha(root.theme.subtext, 0.75)
                                                font.family: root.uiFont
                                                font.pixelSize: 9
                                                elide: Text.ElideRight
                                            }

                                            Rectangle {
                                                anchors.right: parent.right
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: 22
                                                height: 22
                                                radius: 8
                                                color: wifiRefreshHover.hovered ? root.alpha(root.theme.accent, 0.16)
                                                                                : "transparent"

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: "\uf021"
                                                    color: wifiRefreshHover.hovered ? root.theme.accent
                                                                                    : root.alpha(root.theme.subtext, 0.7)
                                                    font.family: root.iconFont
                                                    font.pixelSize: 9
                                                }

                                                HoverHandler { id: wifiRefreshHover; cursorShape: Qt.PointingHandCursor }
                                                TapHandler { onTapped: root.refreshWifi() }
                                            }
                                        }

                                        Text {
                                            visible: root.wifiError !== ""
                                            width: parent.width
                                            text: root.wifiError
                                            color: root.theme.red
                                            font.family: root.uiFont
                                            font.pixelSize: 9
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            visible: root.wifiNetworks.length === 0
                                            width: parent.width
                                            text: root.t("sys.noNetworks")
                                            color: root.alpha(root.theme.subtext, 0.6)
                                            font.family: root.uiFont
                                            font.pixelSize: 9
                                        }

                                        Repeater {
                                            model: root.wifiNetworks.slice(0, 7)

                                            delegate: Column {
                                                required property var modelData
                                                width: parent.width
                                                spacing: 4

                                                Rectangle {
                                                    width: parent.width
                                                    height: 30
                                                    radius: 10
                                                    color: modelData.active
                                                           ? root.alpha(root.theme.accent, 0.12)
                                                           : (wifiRowHover.hovered
                                                                  ? root.alpha(root.theme.accent, 0.07)
                                                                  : "transparent")
                                                    border.width: modelData.active ? 1 : 0
                                                    border.color: root.alpha(root.theme.accent, 0.35)

                                                    Item {
                                                        anchors.fill: parent

                                                        Text {
                                                            id: wifiIcon
                                                            anchors.left: parent.left
                                                            anchors.leftMargin: 8
                                                            anchors.verticalCenter: parent.verticalCenter
                                                            text: "\uf1eb"
                                                            color: modelData.active ? root.theme.accent
                                                                                    : root.alpha(root.theme.subtext, 0.7)
                                                            font.family: root.iconFont
                                                            font.pixelSize: 10
                                                        }

                                                        Text {
                                                            anchors.left: wifiIcon.right
                                                            anchors.leftMargin: 7
                                                            anchors.right: wifiSig.left
                                                            anchors.rightMargin: 6
                                                            anchors.verticalCenter: parent.verticalCenter
                                                            text: modelData.ssid
                                                            color: modelData.active ? root.theme.text
                                                                                    : root.alpha(root.theme.text, 0.85)
                                                            font.family: root.uiFont
                                                            font.pixelSize: 9
                                                            elide: Text.ElideRight
                                                        }

                                                        Text {
                                                            anchors.right: wifiSig.left
                                                            anchors.rightMargin: 6
                                                            anchors.verticalCenter: parent.verticalCenter
                                                            visible: modelData.security !== ""
                                                            text: "\uf023"
                                                            color: root.alpha(root.theme.subtext, 0.55)
                                                            font.family: root.iconFont
                                                            font.pixelSize: 7
                                                        }

                                                        Text {
                                                            id: wifiSig
                                                            anchors.right: parent.right
                                                            anchors.rightMargin: 8
                                                            anchors.verticalCenter: parent.verticalCenter
                                                            text: modelData.active ? "\uf00c"
                                                                                   : (modelData.signal + "%")
                                                            color: modelData.active ? root.theme.accent
                                                                                    : root.alpha(root.theme.subtext, 0.65)
                                                            font.family: root.uiFont
                                                            font.pixelSize: 8
                                                        }
                                                    }

                                                    HoverHandler { id: wifiRowHover; cursorShape: Qt.PointingHandCursor }
                                                    TapHandler { onTapped: root.wifiTap(modelData) }
                                                }

                                                Rectangle {
                                                    visible: root.wifiPasswordFor === modelData.ssid
                                                    width: parent.width
                                                    height: 30
                                                    radius: 10
                                                    color: root.alpha(root.theme.bg, 0.55)
                                                    border.width: 1
                                                    border.color: root.alpha(root.theme.accent, 0.35)

                                                    Item {
                                                        anchors.fill: parent
                                                        anchors.margins: 4

                                                        Rectangle {
                                                            id: passBox
                                                            anchors.left: parent.left
                                                            anchors.right: passActions.left
                                                            anchors.rightMargin: 4
                                                            anchors.top: parent.top
                                                            anchors.bottom: parent.bottom
                                                            radius: 7
                                                            color: root.alpha(root.theme.surfaceHigh, 0.6)

                                                            TextInput {
                                                                id: passInput
                                                                anchors.fill: parent
                                                                anchors.leftMargin: 7
                                                                anchors.rightMargin: 7
                                                                verticalAlignment: TextInput.AlignVCenter
                                                                color: root.theme.text
                                                                selectionColor: root.alpha(root.theme.accent, 0.35)
                                                                selectedTextColor: root.theme.text
                                                                font.family: root.uiFont
                                                                font.pixelSize: 9
                                                                echoMode: TextInput.Password
                                                                passwordCharacter: "•"
                                                                focus: root.wifiPasswordFor === modelData.ssid
                                                                onAccepted: root.wifiConnect(modelData.ssid, text)
                                                            }

                                                            Text {
                                                                anchors.fill: parent
                                                                anchors.leftMargin: 7
                                                                anchors.rightMargin: 7
                                                                verticalAlignment: Text.AlignVCenter
                                                                visible: passInput.text.length === 0
                                                                text: root.t("sys.password")
                                                                color: root.alpha(root.theme.subtext, 0.45)
                                                                font.family: root.uiFont
                                                                font.pixelSize: 9
                                                            }
                                                        }

                                                        Row {
                                                            id: passActions
                                                            anchors.right: parent.right
                                                            anchors.verticalCenter: parent.verticalCenter
                                                            spacing: 10

                                                            Text {
                                                                text: root.wifiConnecting ? "\uf110" : "\uf00c"
                                                                color: root.theme.accent
                                                                font.family: root.iconFont
                                                                font.pixelSize: 10

                                                                HoverHandler { cursorShape: Qt.PointingHandCursor }
                                                                TapHandler {
                                                                    onTapped: root.wifiConnect(modelData.ssid, passInput.text)
                                                                }
                                                            }

                                                            Text {
                                                                text: "\uf00d"
                                                                color: root.alpha(root.theme.subtext, 0.7)
                                                                font.family: root.iconFont
                                                                font.pixelSize: 10

                                                                HoverHandler { cursorShape: Qt.PointingHandCursor }
                                                                TapHandler { onTapped: root.wifiPasswordFor = "" }
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }

                                // -------- audio
                                Item {
                                    width: parent.width
                                    height: 16

                                    Text {
                                        anchors.left: parent.left
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: root.t("audio.title")
                                        color: root.theme.text
                                        font.family: root.uiFont
                                        font.pixelSize: 11
                                        font.bold: true
                                    }
                                }

                                Rectangle {
                                    width: parent.width
                                    height: audioColumn.implicitHeight + 20
                                    radius: 18
                                    color: root.alpha(root.theme.surface, 0.7)
                                    border.width: 1
                                    border.color: root.alpha(root.theme.outline, 0.12)

                                    Column {
                                        id: audioColumn
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.top: parent.top
                                        anchors.margins: 10
                                        spacing: 5

                                        Text {
                                            width: parent.width
                                            text: root.t("sys.output")
                                            color: root.alpha(root.theme.subtext, 0.7)
                                            font.family: root.uiFont
                                            font.pixelSize: 8
                                            font.bold: true
                                        }

                                        Text {
                                            visible: root.audioSinks.length === 0
                                            width: parent.width
                                            text: root.t("sys.noOutputs")
                                            color: root.alpha(root.theme.subtext, 0.55)
                                            font.family: root.uiFont
                                            font.pixelSize: 9
                                        }

                                        Repeater {
                                            model: root.audioSinks

                                            delegate: Rectangle {
                                                required property var modelData
                                                readonly property bool selected: root.audioDefaultSink === modelData.name

                                                width: parent.width
                                                height: 28
                                                radius: 9
                                                color: selected
                                                       ? root.alpha(root.theme.accent, 0.12)
                                                       : (outHover.hovered
                                                              ? root.alpha(root.theme.accent, 0.07)
                                                              : "transparent")

                                                Item {
                                                    anchors.fill: parent

                                                    Text {
                                                        id: outIcon
                                                        anchors.left: parent.left
                                                        anchors.leftMargin: 8
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        text: root.audioIcon(modelData, true)
                                                        color: selected ? root.theme.accent
                                                                        : root.alpha(root.theme.subtext, 0.75)
                                                        font.family: root.iconFont
                                                        font.pixelSize: 10
                                                    }

                                                    Text {
                                                        anchors.left: outIcon.right
                                                        anchors.leftMargin: 7
                                                        anchors.right: parent.right
                                                        anchors.rightMargin: 8
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        text: root.audioLabel(modelData)
                                                        color: selected ? root.theme.text
                                                                        : root.alpha(root.theme.text, 0.82)
                                                        font.family: root.uiFont
                                                        font.pixelSize: 9
                                                        elide: Text.ElideRight
                                                    }
                                                }

                                                HoverHandler { id: outHover; cursorShape: Qt.PointingHandCursor }
                                                TapHandler { onTapped: root.setAudioSink(modelData.name) }
                                            }
                                        }

                                        Rectangle {
                                            width: parent.width
                                            height: 1
                                            color: root.alpha(root.theme.outline, 0.14)
                                        }

                                        Text {
                                            width: parent.width
                                            text: root.t("sys.input")
                                            color: root.alpha(root.theme.subtext, 0.7)
                                            font.family: root.uiFont
                                            font.pixelSize: 8
                                            font.bold: true
                                        }

                                        Text {
                                            visible: root.audioSources.length === 0
                                            width: parent.width
                                            text: root.t("sys.noInputs")
                                            color: root.alpha(root.theme.subtext, 0.55)
                                            font.family: root.uiFont
                                            font.pixelSize: 9
                                        }

                                        Repeater {
                                            model: root.audioSources

                                            delegate: Rectangle {
                                                required property var modelData
                                                readonly property bool selected: root.audioDefaultSource === modelData.name

                                                width: parent.width
                                                height: 28
                                                radius: 9
                                                color: selected
                                                       ? root.alpha(root.theme.accent, 0.12)
                                                       : (inHover.hovered
                                                              ? root.alpha(root.theme.accent, 0.07)
                                                              : "transparent")

                                                Item {
                                                    anchors.fill: parent

                                                    Text {
                                                        id: inIcon
                                                        anchors.left: parent.left
                                                        anchors.leftMargin: 8
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        text: root.audioIcon(modelData, false)
                                                        color: selected ? root.theme.accent
                                                                        : root.alpha(root.theme.subtext, 0.75)
                                                        font.family: root.iconFont
                                                        font.pixelSize: 10
                                                    }

                                                    Text {
                                                        anchors.left: inIcon.right
                                                        anchors.leftMargin: 7
                                                        anchors.right: parent.right
                                                        anchors.rightMargin: 8
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        text: root.audioLabel(modelData)
                                                        color: selected ? root.theme.text
                                                                        : root.alpha(root.theme.text, 0.82)
                                                        font.family: root.uiFont
                                                        font.pixelSize: 9
                                                        elide: Text.ElideRight
                                                    }
                                                }

                                                HoverHandler { id: inHover; cursorShape: Qt.PointingHandCursor }
                                                TapHandler { onTapped: root.setAudioSource(modelData.name) }
                                            }
                                        }

                                        Rectangle {
                                            width: parent.width
                                            height: 1
                                            color: root.alpha(root.theme.outline, 0.14)
                                        }

                                        Row {
                                            width: parent.width
                                            spacing: 6

                                            HosSlider {
                                                width: parent.width - 34
                                                icon: root.micMuted ? "\uf131" : "\uf130"
                                                label: root.t("sys.mic")
                                                value: root.micVolume
                                                onMoved: value => root.setMicVolume(value)
                                            }

                                            Rectangle {
                                                width: 28
                                                height: 22
                                                anchors.bottom: parent.bottom
                                                anchors.bottomMargin: 4
                                                radius: 8
                                                color: root.micMuted
                                                       ? root.alpha(root.theme.red, 0.16)
                                                       : root.alpha(root.theme.surfaceHigh, 0.6)
                                                border.width: 1
                                                border.color: root.micMuted
                                                              ? root.alpha(root.theme.red, 0.45)
                                                              : root.alpha(root.theme.outline, 0.18)

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: root.micMuted ? "\uf131" : "\uf130"
                                                    color: root.micMuted ? root.theme.red
                                                                         : root.alpha(root.theme.subtext, 0.8)
                                                    font.family: root.iconFont
                                                    font.pixelSize: 9
                                                }

                                                HoverHandler { cursorShape: Qt.PointingHandCursor }
                                                TapHandler { onTapped: root.toggleMicMute() }
                                            }
                                        }
                                    }
                                }

                                // -------- batería
                                Item {
                                    width: parent.width
                                    height: 16

                                    Text {
                                        anchors.left: parent.left
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: root.t("sys.battery")
                                        color: root.theme.text
                                        font.family: root.uiFont
                                        font.pixelSize: 11
                                        font.bold: true
                                    }

                                    Text {
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: root.batteryLevel + "%  ·  " + root.batteryStateLabel()
                                        color: root.alpha(root.theme.subtext, 0.7)
                                        font.family: root.uiFont
                                        font.pixelSize: 9
                                    }
                                }

                                Rectangle {
                                    width: parent.width
                                    height: batteryColumn.implicitHeight + 20
                                    radius: 18
                                    color: root.alpha(root.theme.surface, 0.7)
                                    border.width: 1
                                    border.color: root.alpha(root.theme.outline, 0.12)

                                    Column {
                                        id: batteryColumn
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.top: parent.top
                                        anchors.margins: 10
                                        spacing: 8

                                        Rectangle {
                                            width: parent.width
                                            height: 5
                                            radius: 3
                                            color: root.alpha(root.theme.outline, 0.18)

                                            Rectangle {
                                                width: parent.width * Math.max(0, Math.min(1, root.batteryLevel / 100))
                                                height: parent.height
                                                radius: 3
                                                color: root.batteryLevel <= 15 ? root.theme.red
                                                                               : root.theme.accent
                                            }
                                        }

                                        Grid {
                                            width: parent.width
                                            columns: 2
                                            columnSpacing: 10
                                            rowSpacing: 7

                                            Repeater {
                                                model: [
                                                    { label: root.batteryStateRaw === "charging"
                                                             ? root.t("sys.timeFull")
                                                             : root.t("sys.timeLeft"),
                                                      value: root.batteryTimeRaw },
                                                    { label: root.t("sys.powerDraw"),
                                                      value: root.batteryPowerRaw },
                                                    { label: root.t("sys.health"),
                                                      value: root.batteryHealth },
                                                    { label: root.t("sys.cycles"),
                                                      value: root.batteryCycles },
                                                    { label: root.t("sys.chargeLimit"),
                                                      value: root.batteryLimit }
                                                ]

                                                delegate: Column {
                                                    required property var modelData
                                                    width: (parent.width - 10) / 2
                                                    spacing: 1

                                                    Text {
                                                        width: parent.width
                                                        text: modelData.label
                                                        color: root.alpha(root.theme.subtext, 0.65)
                                                        font.family: root.uiFont
                                                        font.pixelSize: 8
                                                    }

                                                    Text {
                                                        width: parent.width
                                                        text: modelData.value !== "" ? modelData.value
                                                                                     : root.t("sys.unknown")
                                                        color: root.theme.text
                                                        font.family: root.uiFont
                                                        font.pixelSize: 10
                                                        font.bold: true
                                                        elide: Text.ElideRight
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }

                                // -------- térmica
                                Item {
                                    width: parent.width
                                    height: 16

                                    Text {
                                        anchors.left: parent.left
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: root.t("sys.thermal")
                                        color: root.theme.text
                                        font.family: root.uiFont
                                        font.pixelSize: 11
                                        font.bold: true
                                    }

                                    Text {
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: root.t("sys.readOnly")
                                        color: root.alpha(root.theme.subtext, 0.55)
                                        font.family: root.uiFont
                                        font.pixelSize: 8
                                    }
                                }

                                Rectangle {
                                    width: parent.width
                                    height: thermalGrid.implicitHeight + 20
                                    radius: 18
                                    color: root.alpha(root.theme.surface, 0.7)
                                    border.width: 1
                                    border.color: root.alpha(root.theme.outline, 0.12)

                                    Grid {
                                        id: thermalGrid
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.top: parent.top
                                        anchors.margins: 10
                                        columns: 2
                                        columnSpacing: 10
                                        rowSpacing: 9

                                        Repeater {
                                            model: [
                                                { icon: "\uf2c9", label: root.t("sys.cpuTemp"),
                                                  value: root.cpuTemp + " °C" },
                                                { icon: "\uf0a0", label: root.t("sys.nvmeTemp"),
                                                  value: root.nvmeTemp + " °C" },
                                                { icon: "\uf1eb", label: root.t("sys.wifiTemp"),
                                                  value: root.wifiTemp + " °C" },
                                                { icon: "\uf863", label: root.t("sys.fan"),
                                                  value: root.fanRpm + " " + root.t("sys.rpm") }
                                            ]

                                            delegate: Column {
                                                required property var modelData
                                                width: (parent.width - 10) / 2
                                                spacing: 2

                                                Row {
                                                    spacing: 6

                                                    Text {
                                                        text: modelData.icon
                                                        color: root.alpha(root.theme.accent, 0.7)
                                                        font.family: root.iconFont
                                                        font.pixelSize: 9
                                                    }

                                                    Text {
                                                        text: modelData.label
                                                        color: root.alpha(root.theme.subtext, 0.7)
                                                        font.family: root.uiFont
                                                        font.pixelSize: 9
                                                    }
                                                }

                                                Text {
                                                    text: modelData.value
                                                    color: root.theme.text
                                                    font.family: root.uiFont
                                                    font.pixelSize: 12
                                                    font.bold: true
                                                }
                                            }
                                        }
                                    }
                                }

                                // -------- luz nocturna
                                Item {
                                    width: parent.width
                                    height: 16

                                    Text {
                                        anchors.left: parent.left
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: root.t("sys.nightLight")
                                        color: root.theme.text
                                        font.family: root.uiFont
                                        font.pixelSize: 11
                                        font.bold: true
                                    }

                                    Text {
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: root.nightLightOn ? root.t("sys.nightOn")
                                                                : root.t("sys.nightOff")
                                        color: root.nightLightOn ? root.theme.accent
                                                                 : root.alpha(root.theme.subtext, 0.6)
                                        font.family: root.uiFont
                                        font.pixelSize: 9
                                    }
                                }

                                Rectangle {
                                    width: parent.width
                                    height: nightColumn.implicitHeight + 20
                                    radius: 18
                                    color: root.alpha(root.theme.surface, 0.7)
                                    border.width: 1
                                    border.color: root.alpha(root.theme.outline, 0.12)

                                    Column {
                                        id: nightColumn
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.top: parent.top
                                        anchors.margins: 10
                                        spacing: 6

                                        Item {
                                            width: parent.width
                                            height: 24

                                            Text {
                                                id: nightIcon
                                                anchors.left: parent.left
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: "\uf186"
                                                color: root.nightLightOn ? root.theme.accent
                                                                         : root.alpha(root.theme.subtext, 0.7)
                                                font.family: root.iconFont
                                                font.pixelSize: 11
                                            }

                                            Text {
                                                anchors.left: nightIcon.right
                                                anchors.leftMargin: 8
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: root.nightLightOn ? root.t("sys.nightOn")
                                                                        : root.t("sys.nightOff")
                                                color: root.alpha(root.theme.text, 0.85)
                                                font.family: root.uiFont
                                                font.pixelSize: 9
                                            }

                                            Rectangle {
                                                anchors.right: parent.right
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: 36
                                                height: 20
                                                radius: 10
                                                color: root.nightLightOn
                                                       ? root.alpha(root.theme.accent, 0.75)
                                                       : root.alpha(root.theme.surfaceHigh, 0.9)

                                                Rectangle {
                                                    width: 16
                                                    height: 16
                                                    radius: 8
                                                    y: 2
                                                    x: root.nightLightOn ? parent.width - width - 2 : 2
                                                    color: root.nightLightOn ? root.theme.bg
                                                                            : root.alpha(root.theme.subtext, 0.85)

                                                    Behavior on x {
                                                        NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
                                                    }
                                                }

                                                HoverHandler { cursorShape: Qt.PointingHandCursor }
                                                TapHandler { onTapped: root.setNightLight(!root.nightLightOn) }
                                            }
                                        }

                                        HosSlider {
                                            width: parent.width
                                            icon: "\uf2c9"
                                            label: root.t("sys.nightTemp")
                                            value: root.nightLightTemp
                                            minValue: 3000
                                            maxValue: 6500
                                            step: 100
                                            suffix: "K"
                                            onMoved: value => root.setNightLightTemp(value)
                                        }

                                        Text {
                                            width: parent.width
                                            wrapMode: Text.WordWrap
                                            text: root.t("sys.nightHint")
                                            color: root.alpha(root.theme.subtext, 0.6)
                                            font.family: root.uiFont
                                            font.pixelSize: 8
                                            lineHeight: 1.2
                                        }
                                    }
                                }

                                // -------- sesión
                                Item {
                                    width: parent.width
                                    height: 16

                                    Text {
                                        anchors.left: parent.left
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: root.t("sys.session")
                                        color: root.theme.text
                                        font.family: root.uiFont
                                        font.pixelSize: 11
                                        font.bold: true
                                    }
                                }

                                Grid {
                                    width: parent.width
                                    columns: 2
                                    spacing: 8

                                    Repeater {
                                        model: [
                                            { action: "lock", icon: "\uf023", label: "sys.lock" },
                                            { action: "suspend", icon: "\uf186", label: "sys.suspend" },
                                            { action: "reboot", icon: "\uf01e", label: "sys.reboot" },
                                            { action: "poweroff", icon: "\uf011", label: "sys.shutdown" }
                                        ]

                                        delegate: Rectangle {
                                            required property var modelData

                                            readonly property bool pending: root.pendingSession === modelData.action
                                            readonly property bool danger: modelData.action === "reboot"
                                                                           || modelData.action === "poweroff"

                                            width: (parent.width - 8) / 2
                                            height: 40
                                            radius: 14
                                            color: pending
                                                   ? root.alpha(root.theme.red, 0.16)
                                                   : (sessionHover.hovered
                                                          ? root.alpha(root.theme.accent, 0.10)
                                                          : root.alpha(root.theme.surface, 0.7))
                                            border.width: 1
                                            border.color: pending
                                                          ? root.alpha(root.theme.red, 0.5)
                                                          : root.alpha(root.theme.outline, 0.14)

                                            Row {
                                                anchors.centerIn: parent
                                                spacing: 6

                                                Text {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    text: modelData.icon
                                                    color: pending ? root.theme.red
                                                                   : (danger
                                                                          ? root.alpha(root.theme.red, 0.85)
                                                                          : root.alpha(root.theme.accent, 0.85))
                                                    font.family: root.iconFont
                                                    font.pixelSize: 10
                                                }

                                                Text {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    text: pending ? root.t("sys.confirm")
                                                                  : root.t(modelData.label)
                                                    color: pending ? root.theme.red
                                                                   : root.alpha(root.theme.text, 0.88)
                                                    font.family: root.uiFont
                                                    font.pixelSize: 9
                                                    font.bold: true
                                                }
                                            }

                                            HoverHandler { id: sessionHover; cursorShape: Qt.PointingHandCursor }
                                            TapHandler {
                                                onTapped: root.requestSession(modelData.action)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        visible: ccFlick.contentHeight > ccFlick.height + 1
                        anchors.right: parent.right
                        anchors.rightMargin: 4
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.topMargin: 18
                        anchors.bottomMargin: 18
                        width: 3
                        radius: 1.5
                        color: root.alpha(root.theme.outline, 0.12)

                        Rectangle {
                            width: parent.width
                            height: Math.max(24, ccFlick.height * ccFlick.height
                                                 / Math.max(1, ccFlick.contentHeight))
                            y: (parent.height - height) * Math.max(0, Math.min(1,
                                   ccFlick.contentY / Math.max(1, ccFlick.contentHeight - ccFlick.height)))
                            radius: 1.5
                            color: root.alpha(root.theme.accent, 0.4)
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
