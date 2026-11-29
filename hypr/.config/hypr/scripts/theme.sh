#!/usr/bin/env bash
THEMES="$HOME/dotfiles/themes"
ICONS="$HOME/.local/share/icons"
tmpicon="${XDG_RUNTIME_DIR:-/tmp}/theme-current-icon.svg"

find_wall() {
    find "$1" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | head -1
}

theme_name() {
    if [ -f "$THEMES/$1/name" ]; then head -1 "$THEMES/$1/name"; else echo "$1"; fi
}

if [ -n "$1" ]; then
    theme="$1"
else
    current="$(readlink "$THEMES/current")"

    # El tema activo primero, luego el resto
    dirs=()
    [ -n "$current" ] && [ -d "$THEMES/$current" ] && dirs+=("$current")
    for d in "$THEMES"/*/; do
        t="$(basename "${d%/}")"
        [ "$t" = "current" ] || [ "$t" = "$current" ] && continue
        dirs+=("$t")
    done

    menu=""
    for t in "${dirs[@]}"; do
        icon="$THEMES/$t/icon/icon.svg"
        # Icono del tema activo a media opacidad
        if [ "$t" = "$current" ] && [ -f "$icon" ]; then
            sed 's/<svg/<svg opacity="0.5"/' "$icon" > "$tmpicon"
            icon="$tmpicon"
        fi
        menu+="$(theme_name "$t")\0icon\x1f${icon}\n"
    done

    active=""
    [ "${dirs[0]}" = "$current" ] && active="-a 0"

    idx=$(printf "%b" "$menu" | rofi -dmenu -i -format i $active \
        -theme ~/.config/rofi/themes-menu.rasi \
        -theme-str "listview { columns: ${#dirs[@]}; }")
    [ -z "$idx" ] && exit 0
    theme="${dirs[$idx]}"
fi

[ -n "$theme" ] && [ -d "$THEMES/$theme" ] || { notify-send "Tema no encontrado: $theme"; exit 1; }

# Activa el tema
ln -sfn "$theme" "$THEMES/current"

# Iconos Chicago95 con los colores del tema
if [ -d "$ICONS/Chicago95-$theme" ]; then
    ln -sfn "Chicago95-$theme" "$ICONS/Chicago95-current"
    gsettings set org.gnome.desktop.interface icon-theme "Chicago95-$theme"
fi

# Fondo al instante
wall="$(find_wall "$THEMES/$theme")"
[ -n "$wall" ] && hyprctl hyprpaper wallpaper ",$wall"

# Recarga colores
hyprctl reload
killall -SIGUSR2 waybar
makoctl reload

notify-send "Tema: $(theme_name "$theme")"
