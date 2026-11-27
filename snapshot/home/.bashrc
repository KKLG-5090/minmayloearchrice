#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '
cursor() {
    $HOME/.local/share/applications/Cursor.AppImage "$@" > /dev/null 2>&1 &
}

eval "$(zoxide init bash)"

ff() {
    local tmp cwd
    tmp="$(mktemp -t yazi-cwd.XXXXXX)" || return
    command yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    if [[ -n $cwd && $cwd != "$PWD" && -d $cwd ]]; then
        builtin cd -- "$cwd"
    fi
    command rm -f -- "$tmp"
}
export EDITOR=nvim
export VISUAL=nvim
