#
# ~/.bashrc
#
[[ $- == *i* ]] && source /usr/share/blesh/ble.sh --noattach

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# Historial
HISTSIZE=10000
HISTFILESIZE=20000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='\[\e[1;34m\]\u\[\e[0m\]@\[\e[1;35m\]\h \[\e[1;36m\]\w\[\e[0m\]\n❯ '

if [[ ${BLE_VERSION-} ]]; then
    ble-import -d integration/fzf-completion
    ble-import -d integration/fzf-key-bindings
else
    eval "$(fzf --bash)"
fi

[[ ${BLE_VERSION-} ]] && ble-attach
