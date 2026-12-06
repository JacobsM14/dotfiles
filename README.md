# dotfiles

Arch Linux + Hyprland (config en Lua), gestionado con [GNU Stow](https://www.gnu.org/software/stow/).
Cada carpeta de primer nivel es un paquete de Stow, salvo `themes/`, que se usa por ruta.

> Varias rutas asumen que el repo está en `~/dotfiles`.

## Instalación

```sh
# con el repo en ~/dotfiles
~/dotfiles/install.sh            # tema por defecto: voyage
~/dotfiles/install.sh cliper     # o el que quieras
```

`install.sh` instala `pkglist.txt` (pacman) y `pkglist-aur.txt` (yay), crea `themes/current`,
hace `stow` de todos los paquetes, genera los iconos Chicago95 de cada tema, ajusta GTK por
`gsettings`, define las apps por defecto (`xdg-mime`) y activa los servicios del sistema.
Se puede volver a ejecutar sin problema.

## Paquetes

| Paquete       | Qué hay                                                                 |
|---------------|-------------------------------------------------------------------------|
| `bash`        | `.bashrc` (ble.sh + fzf), `.bash_profile` (entorno y `exec start-hyprland` en tty1) |
| `hypr`        | `hyprland.lua` + `conf/*.lua`, `hyprlock.conf`, `hypridle.conf`, `hyprpaper.conf`, `scripts/` |
| `waybar`      | barra superior; colores en `colors.css` → tema                          |
| `foot`        | terminal; colores en el tema (`include=`)                               |
| `fuzzel`      | lanzador (SUPER+R); colores en el tema (`include=`)                     |
| `rofi`        | solo el menú de temas (`themes-menu.rasi`); colores en `colors.rasi` → tema |
| `mako`        | notificaciones; colores en el tema (`include=`)                         |
| `gtk`         | `settings.ini` y `gtk.css` → tema                                       |
| `nvim`        | LazyVim (ñ / ç hacen de `[` / `]` en teclado español)                   |
| `fonts`       | Azeret Mono y Pixelify Sans                                             |
| `apps-hidden` | `.desktop` con `NoDisplay=true` para ocultarlos del lanzador            |
| `spotify`     | `spotify-flags.conf` (Wayland nativo)                                   |

## Temas

`themes/current` es un symlink al tema activo; todas las configs leen de ahí.
Se cambia con **SUPER+T** (menú de rofi) o con `~/.config/hypr/scripts/theme.sh <tema>`.

Cada tema (`themes/<tema>/`) lleva:

| Archivo          | Para                                       |
|------------------|--------------------------------------------|
| `name`           | nombre visible en el menú                  |
| `wallpaper.*`    | fondo (jpg/png/webp)                       |
| `icon/icon.svg`  | icono en el menú de temas                  |
| `waybar.css`     | **paleta de referencia** (`bg surface fg muted accent accent2 urgent`) |
| `hypr.lua`       | bordes y color de fondo de Hyprland        |
| `foot.ini`       | `[colors-dark]` del terminal               |
| `fuzzel.ini`     | `[colors]` del lanzador                    |
| `rofi.rasi`      | variables de color de rofi                 |
| `mako`           | colores de las notificaciones              |
| `hyprlock.conf`  | lock screen: paleta, tonos de relieve Win95 (`$hilight $light $shadow $dkshadow`) y `$wallpaper` (si cambias la extensión del fondo, cámbiala aquí) |
| `gtk3.css` / `gtk4.css` | colores de GTK                      |

**Tema nuevo:** copia una carpeta existente, cambia los colores en todos los archivos
(partiendo de `waybar.css`), pon el fondo y el icono, y ejecuta
`~/.config/hypr/scripts/gen-icons.sh` (lee el `accent` de `waybar.css`).

## Atajos (SUPER = tecla Windows)

| Atajo                    | Acción                              |
|--------------------------|-------------------------------------|
| SUPER+Q / E / R / B      | terminal / Thunar / lanzador / Zen  |
| SUPER+T                  | cambiar tema                        |
| SUPER+L                  | bloquear (lock screen estilo ventana Win95) |
| SUPER+C                  | cerrar ventana                      |
| SUPER+V / P / J / F      | flotante / pseudo / cambiar split / maximizar |
| SUPER+M                  | salir de Hyprland                   |
| SUPER+flechas            | mover el foco                       |
| SUPER+SHIFT+flechas      | mover ventana                       |
| SUPER+CTRL+flechas       | intercambiar ventana                |
| SUPER+CTRL+SHIFT+flechas | redimensionar ventana (mantener para seguir) |
| SUPER+1…0 / SUPER+SHIFT+1…0 | ir a escritorio / mover ventana  |
| SUPER+S / SUPER+SHIFT+S  | scratchpad / mover al scratchpad    |
| Print / SHIFT+Print      | captura de región / pantalla completa (`~/Pictures/Screenshots` + portapapeles) |
| 3 dedos horizontal       | cambiar de escritorio               |

Inactividad (hypridle): bloquea a los 5 min, apaga la pantalla a los 5,5 y suspende a los 15.

Emulador de Android: al abrirse se coloca a la derecha con el 20 % del ancho, y lo mantiene
al moverlo con SUPER+SHIFT+flechas (`conf/emulator.lua`).

## Mantenimiento

```sh
# Después de instalar o quitar paquetes
pacman -Qqen > ~/dotfiles/pkglist.txt
pacman -Qqem > ~/dotfiles/pkglist-aur.txt

# Después de actualizar chicago95-icon-theme-git o cambiar un accent
# (también genera las llaves y el candado ×2 de la lock screen: Chicago95-<tema>/hyprlock/)
~/.config/hypr/scripts/gen-icons.sh
```
