#!/usr/bin/env bash
# Bootstrap de los dotfiles en un Arch recién instalado (o para re-sincronizar uno existente).
# Se puede ejecutar varias veces: cada paso comprueba antes lo que ya está hecho.
#
#   ~/dotfiles/install.sh [tema]      (tema por defecto: voyage)
set -euo pipefail

DOTFILES="$HOME/dotfiles"
THEME="${1:-voyage}"
PACKAGES=(bash foot fuzzel gtk hypr mako nvim rofi waybar fonts apps-hidden spotify)

step() { printf '\n\033[1;35m==> %s\033[0m\n' "$*"; }

[ "$EUID" -ne 0 ] || { echo "No lo ejecutes como root (usa tu usuario; pedirá sudo cuando haga falta)."; exit 1; }
[ "$(cd "$(dirname "$0")" && pwd -P)" = "$(cd "$DOTFILES" && pwd -P)" ] \
    || { echo "Los dotfiles tienen que estar en $DOTFILES (hay rutas que lo asumen)."; exit 1; }
[ -d "$DOTFILES/themes/$THEME" ] || { echo "No existe el tema: $THEME"; exit 1; }
cd "$DOTFILES"

step "Paquetes oficiales"
sudo pacman -S --needed - < pkglist.txt

step "AUR (yay)"
if ! command -v yay >/dev/null; then
    tmp="$(mktemp -d)"
    git clone https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
    (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
    rm -rf "$tmp"
fi
# Los *-debug los genera makepkg en local; no existen en el AUR
grep -v -- '-debug$' pkglist-aur.txt | yay -S --needed -

step "Tema activo: $THEME"
[ -e themes/current ] || ln -sfn "$THEME" themes/current

step "Stow"
# Directorios compartidos por varios paquetes o donde escriben apps (p. ej. marcadores de GTK):
# si existen, stow no los convierte en un symlink hacia el repo
mkdir -p ~/.config/gtk-3.0 ~/.config/gtk-4.0 ~/.local/share/applications ~/.local/share/fonts ~/.local/share/icons
# Los bash de /etc/skel chocan con stow: se mueven a ~/.dotfiles-orig
for f in .bashrc .bash_profile .bash_logout; do
    if [ -f "$HOME/$f" ] && [ ! -L "$HOME/$f" ]; then
        mkdir -p ~/.dotfiles-orig && mv -v "$HOME/$f" ~/.dotfiles-orig/
    fi
done
stow -v -t "$HOME" "${PACKAGES[@]}"

step "Fuentes"
fc-cache -f

step "Iconos Chicago95 por tema (tarda un rato)"
~/.config/hypr/scripts/gen-icons.sh
current="$(readlink themes/current)"
[ -d ~/.local/share/icons/"Chicago95-$current" ] && ln -sfn "Chicago95-$current" ~/.local/share/icons/Chicago95-current

step "GTK (en Wayland GTK lee gsettings, no settings.ini)"
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface font-name    'Azeret Mono 10'
gsettings set org.gnome.desktop.interface cursor-theme 'Adwaita'
gsettings set org.gnome.desktop.interface cursor-size  20
gsettings set org.gnome.desktop.interface icon-theme   "Chicago95-$current"

step "Aplicaciones por defecto"
# Por xdg-mime y no por stow: GLib reescribe mimeapps.list de golpe y rompería el symlink
xdg-mime default zen.desktop x-scheme-handler/http x-scheme-handler/https text/html application/xhtml+xml
xdg-mime default thunar.desktop inode/directory

step "Servicios"
sudo systemctl enable NetworkManager bluetooth power-profiles-daemon ufw

step "Listo"
echo "Inicia sesión en tty1 y arrancará Hyprland. Cambia de tema con SUPER+T."
echo "Si el firewall no está activo todavía: sudo ufw enable"
