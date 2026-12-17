# Hypernight

Dotfiles de Hyprland con una barra y un control center hechos en Quickshell, acento automático desde el wallpaper y selector de fondos en mosaico hexagonal.

## Estructura

```
home/.config/        configuración de Hyprland, Quickshell, terminales, dunst, fuzzel, cava, btop, fish, matugen, GTK y Kvantum
home/.bashrc .zshrc
wallpapers/WPForDF/  fondos usados por el selector
scripts/             comprobación de secretos
install.sh           instalación por symlinks
```

## Instalación

Un solo comando:

```bash
curl -fsSL https://raw.githubusercontent.com/mAlkkXD/Hypernight/main/install.sh | bash
```

Clona en `~/Hypernight` (o actualiza si ya existe), **instala las dependencias** y después crea los symlinks. Lo que ya exista se mueve a `~/.dotfiles-backup/<fecha>/`.

El orden es siempre el mismo: primero los paquetes, luego los dotfiles.

También se puede hacer manual:

```bash
git clone https://github.com/mAlkkXD/Hypernight.git
cd Hypernight
./install.sh --dry-run   # ver qué haría
./install.sh             # dependencias + dotfiles
```

O con `make install`, `make dry-run` y `make update`.

### Opciones

| Flag | Efecto |
|---|---|
| `--dry-run` | Muestra lo que haría sin tocar nada |
| `--no-deps` | Solo aplica los dotfiles, sin instalar paquetes |
| `--deps-only` | Solo instala dependencias, sin tocar los dotfiles |

Con `curl | bash` los flags se pasan así:

```bash
curl -fsSL https://raw.githubusercontent.com/mAlkkXD/Hypernight/main/install.sh | bash -s -- --no-deps
```

Variables: `HYPERNIGHT_DIR` cambia el destino del clon.

### Dependencias

El instalador usa `pacman` (Arch/CachyOS) y, si no existe, `apt`, `dnf` o `zypper`. Los paquetes que solo están en AUR se instalan con `yay` o `paru` si están disponibles.

```
git curl
hyprland quickshell swaybg
kitty dolphin pavucontrol
dunst fuzzel cava btop starship fish
matugen imagemagick python
grim slurp swappy wl-clipboard cliphist hyprshot
hypridle hyprlock wlogout
networkmanager bluez bluez-utils
brightnessctl playerctl lyrics-git python-pillow
upower lm_sensors hyprsunset
fastfetch intel-gpu-tools
pipewire wireplumber pipewire-pulse
xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
libnotify kvantum ttf-jetbrains-mono-nerd
```

Fuentes e iconos del rice (`candy-icons`, `mizuki-psekai-cursor`, `Google Sans Flex`) no están en los repos oficiales y hay que ponerlos a mano.

Después de instalar, ajusta:

- `~/.config/hypr/conf/monitors.lua` para tus salidas.
- `~/.config/quickshell/wallpaper.json` con las rutas de tus fondos.
- Arranca la sesión de Hyprland: el shell, `dunst`, `hypridle` y `wallpaper.sh sync` se lanzan desde `autostart.lua` según el perfil activo. Al conectar o desconectar un monitor, sus hooks dejan el wallpaper guardado de cada salida en su sitio (`wallpaper.json`) y limpian el `swaybg` de la salida que se fue.

## Atajos principales

| Atajo | Acción |
|---|---|
| `Super+Return` | terminal (kitty) |
| `Super+R` | lanzador (fuzzel) |
| `Super+X` | control center |
| `Super+W` | selector de fondos |
| `Super+V` | historial de portapapeles |
| `Super+A` | pavucontrol |
| `Super+Escape` | menú de apagado |
| `Super+F` | pantalla completa |
| `Super+Space` | flotante |
| `Super+1..0` | workspaces |
| `Print` / `Shift+Print` | captura de región / completa |

La lista completa está en `home/.config/hypr/conf/keybinds.lua`.

## Perfiles: Hypernight y Hyperlight

Hyprland tiene dos perfiles visuales que comparten paleta, acento automático y wallpaper. El perfil activo vive en `~/.config/hypr/.profile`:

| Perfil | Qué cambia |
|---|---|
| `hypernight` | No toca nada: es el ricing de siempre (barra superior, radios 14, glow activo) |
| `hyperlight` | Radios 24, superficies sólidas, sin glow, sombra amplia, curvas y resortes propios, y el shell Hyperlight |

El cambio se hace desde el **control center** (`Super+X`, pestaña General, selector de perfil) o desde la terminal:

```bash
hypr-profile            # muestra el perfil activo
hypr-profile hyperlight # cambia a Hyperlight
hypr-profile hypernight # vuelve al perfil de siempre
hypr-profile toggle     # alterna
```

`hypr-profile` escribe el perfil, recarga Hyprland, reinicia Quickshell con el shell correcto y reinicia `dunst` con su configuración. El log queda en `~/.cache/hypr-profile.log`.

El perfil Hyperlight añade:

- **Píldora superior**: workspace, ventana enfocada, reloj, Wi-Fi, volumen, batería y badge del perfil.
- **Dock inferior flotante**: kitty, dolphin, firefox, discord, pavucontrol y lanzador, con indicador de ventanas abiertas.
- **Widgets de escritorio**: reloj/fecha y estadísticas de CPU, RAM, GPU y batería en una capa inferior.
- **Centro de control rediseñado**: las mismas funciones que Hypernight en tres pestañas (General, Energía y Sistema), con estética compacta: perfil, media, volumen, brillo, acento manual/automático, fondos, idiomas de teclado e interfaz, calendario, Wi-Fi con contraseña, audio de salida/entrada, micrófono, batería, térmicas, luz nocturna, energía y sesión con confirmación.
- **Selector de fondos** con miniaturas hexagonales y botón propio en la cabecera del centro de control.
- **Lock screen y notificaciones** con estilos propios (`hyprlock-hyperlight.conf` y `dunstrc.hyperlight`).
- La píldora y el dock reservan su espacio (las ventanas no quedan debajo) y se ocultan en pantalla completa.
- El dock se oculta a los 4 s de inactividad y reaparece al acercar el mouse al borde inferior; al ocultarse, la ventana recupera ese espacio.
- Con un Short de YouTube cargado (MPRIS) el dock conserva su zona reservada aunque esté oculto, para que el vídeo no salte al redimensionar la ventana.
- Barra de 34 px y dock de 52 px, con 8 px de margen, para dejar más sitio a las ventanas.
- El lanzador del dock usa el logo de CachyOS.

El shell Hyperlight es independiente: se lanza con `quickshell -p ~/.config/quickshell/hyperlight` para no chocar con el `shell.qml` por defecto. `scripts/cc.sh` enruta los comandos IPC (`toggle`, `wallpaper`, `profile`, etc.) al shell que esté activo.

## Acento automático

`scripts/accent-from-wallpaper.sh` toma el wallpaper del monitor enfocado desde `wallpaper.json`, extrae el tono dominante y actualiza `theme.json`. Quickshell lo vigila y recolorea la interfaz. `recolor.sh` hace lo mismo con matugen.

`fastfetch` y `fuzzel` leen `theme.json` en cada arranque, así que también siguen el acento automáticamente. El de fuzzel es un wrapper en `~/.local/bin/fuzzel` que pasa los colores como `--override` (no hace falta tocar `fuzzel.ini`).

## Terminales en el accent

Los wrappers de `lavat`, `cava`, `unimatrix`, `pipes.sh` y `lyrics` llaman a `~/.local/bin/term-accent` al arrancar. Mientras el TUI está abierto, esa terminal:

- usa el `accent` de `theme.json` como color de texto, cursor y paleta 1–7;
- baja la opacidad del fondo a `0.7` (el resto de terminales sigue opaca).

Además `term-accent watch` vigila `theme.json`: si el wallpaper cambia y el acento dominante es otro, recolorea la ventana en vivo sin reiniciar el TUI. Al salir se restauran los colores originales de esa ventana y la opacidad. Necesita `allow_remote_control yes` y `dynamic_background_opacity yes` en `kitty.conf`.

`lavat` corre en modo paleta (`-c cyan -k magenta -R 2`): la paleta 6 es el `accent` y la 5 el `accentSoft`, así que también cambia en vivo.

## Modos de energía

El control center (`Super+X`) tiene tres pestañas: **General**, **Energía** y **Sistema**. Los modos se aplican al instante y no se guardan: cada sesión arranca en Equilibrado.

| Modo | Qué hace |
|---|---|
| Ahorro de energía / Power Saver | perfil `power-saver` |
| Equilibrado / Power Balanced | perfil `balanced` |
| Rendimiento / Power Performance | perfil `performance` |
| Maximus Gaming | perfil `performance` + todos los efectos de Hyprland apagados (blur, glow, sombras, animaciones, redondeo y opacidades a 1.0) + visualizador `cava` y animaciones de Quickshell pausados |

`~/.local/bin/power-mode` aplica los cambios (`get`, `saver`, `balanced`, `performance`, `maximus`). Al salir de Maximus hace `hyprctl reload` y vuelve el config de Hyprland. `autostart.lua` arranca siempre en `balanced`.

## Pestaña Sistema

La tercera pestaña del control center reúne el estado del portátil. Solo refresca mientras está abierta: cada 3 s consulta `nmcli`, `upower`, `sensors -j`, `wpctl` y los dispositivos de audio.

| Sección | Qué muestra y qué permite |
|---|---|
| Red | Lista Wi-Fi con señal, seguridad y red activa. Conectar, desconectar, campo de contraseña para redes nuevas, IP local y botón de refresco |
| Audio | Salidas y entradas de PipeWire (`pactl`), dispositivo predeterminado, volumen y mute del micrófono |
| Batería | Tiempo restante o de carga, consumo, salud, ciclos y límite de carga actual. Solo lectura |
| Térmica | CPU, NVMe y Wi-Fi en °C, y RPM del ventilador `dell_smm`. Solo lectura |
| Luz nocturna | Interruptor y temperatura de color de 3000 a 6500 K con `hyprsunset`. Se guarda en `settings.json` |
| Sesión | Bloquear, suspender, reiniciar y apagar. Reiniciar y apagar piden confirmación |

El ventilador no escribe PWM y el límite de carga no se modifica: ambos se muestran para no pelearse con el EC/BIOS. `hyprsunset` se arranca solo cuando la luz nocturna está encendida.

## Letra de Spotify

`home/.local/bin/lyrics` envuelve `lyrics-git` (LRCLIB) y sincroniza la letra con lo que suena en Spotify usando `playerctl`. La muestra en su idioma original, sin traducir.

| Comando | Acción |
|---|---|
| `lyrics` | TUI con la letra sincronizada (`Ctrl+C` para salir) |
| `lyrics --dump` | imprime la letra completa |
| `lyrics --offset 0.5` | adelanta la sincronía medio segundo |
| `lyrics --no-viz` | sin el visualizador de `cava` |
| `lyrics fetch ...` | pasa los argumentos al `lyrics` original |

La letra se muestra como un cartel: **solo la línea actual**, centrada y en grande, con la tipografía pixel `DotGothic16` rasterizada a bloques de terminal. El progreso va en el borde inferior y, si hay sitio, tres filas de barras de `cava` encima. En terminales pequeñas donde la letra grande no cabe, cae a la línea actual en tamaño normal (sin vista de karaoke).

`DotGothic16` se instala desde `home/.local/share/fonts/` (licencia OFL incluida); sin esa fuente el comando sigue funcionando con el modo de texto normal.

## Fastfetch

`home/.local/bin/fastfetch` envuelve al binario del sistema: elige una de las cuatro imágenes de `home/.local/share/fastfetch/pfp/` al azar en cada arranque, la pinta con el protocolo de imágenes de kitty y colorea claves y barras con el `accent` de `theme.json` (así que cambia con el fondo de pantalla).

Solo muestra tres datos: uso de CPU, uso de GPU y memoria RAM.

- El uso de la GPU Intel (Iris Xe) sale de `intel_gpu_top`, que necesita `CAP_PERFMON`; el instalador se lo concede. Si no está disponible, en su lugar muestra la frecuencia actual.
- Si le pasas `--logo` a mano, se usa ese logo y no se toca nada.

## Secretos

`scripts/check-secrets.sh` escanea claves de API, tokens y claves privadas. Está enganchado como hook de pre-commit:

```bash
git config core.hooksPath .githooks
```

También lee `~/.config/hypernight/deny.txt` (fuera del repo) con cadenas que nunca deben subirse.
