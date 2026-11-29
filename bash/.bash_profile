#
# ~/.bash_profile
#

# Entorno de la sesión (Hyprland y todo lo que lanza lo heredan)
export EDITOR=nvim
export VISUAL=nvim
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
esac

# Login en tty1 → Hyprland. Va antes de .bashrc: no hace falta cargar ble.sh para hacer exec.
if [ -z "$WAYLAND_DISPLAY" ] && [ "$XDG_VTNR" = 1 ]; then
	exec start-hyprland
fi

[[ -f ~/.bashrc ]] && . ~/.bashrc
