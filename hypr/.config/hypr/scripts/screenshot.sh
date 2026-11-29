#!/usr/bin/env bash
# Captura de pantalla: screenshot.sh [region|full]
# Guarda en ~/Pictures/Screenshots, copia al portapapeles y avisa.
set -euo pipefail

mode="${1:-region}"
dir="$HOME/Pictures/Screenshots"
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
mkdir -p "$dir"

case "$mode" in
    region)
        geom="$(slurp -d)" || exit 0   # Esc cancela
        grim -g "$geom" "$file"
        ;;
    full)
        grim "$file"
        ;;
    *)
        echo "Uso: $(basename "$0") [region|full]" >&2
        exit 1
        ;;
esac

wl-copy --type image/png < "$file"
notify-send -i "$file" "Captura guardada" "$(basename "$file")"
