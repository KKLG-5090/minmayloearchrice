set fish_greeting
set -gx EDITOR nvim
set -gx VISUAL nvim

if status is-interactive
    alias ls 'ls --color=auto'
    alias grep 'grep --color=auto'
end

function cursor
    $HOME/.local/share/applications/Cursor.AppImage $argv >/dev/null 2>&1 &
    disown $last_pid
end

function ff
    set -l cwd_file (mktemp -t yazi-cwd.XXXXXX)
    or return 1
    command yazi $argv --cwd-file=$cwd_file
    set -l yazi_status $status
    set -l cwd (string split0 <$cwd_file)
    if test -n "$cwd"; and test "$cwd" != "$PWD"; and test -d "$cwd"
        builtin cd -- $cwd
    end
    command rm -- $cwd_file
    return $yazi_status
end

function codex
    set -lx FORCE_COLOR 1
    command codex $argv
end

# Kitty's DMS-generated palette is the current light/dark mode source.
function __sync_dms_terminal_theme
    set -l kitty_theme $HOME/.config/kitty/dank-theme.conf
    if test -r $kitty_theme; and string match -rq '^background[[:space:]]+#16130b' <$kitty_theme
        set -gx STARSHIP_CONFIG $HOME/.config/starship-dark.toml
        set -gx ATAC_THEME $HOME/.config/atac/tifa-ice-dark.toml
        set -g fish_color_normal e9e2d4
        set -g fish_color_command e0c46d
        set -g fish_color_keyword e0c46d
        set -g fish_color_quote accfaf
        set -g fish_color_param cec6b4
        set -g fish_color_option d4c6a1
        set -g fish_color_operator e0c46d
        set -g fish_color_error ffb4ab
        set -g fish_color_valid_path --underline
        set -g fish_color_autosuggestion 979080
        set -g fish_color_search_match --background=4f462a
        set -g fish_color_selection --background=564500
        set -g fish_color_cancel ffb4ab
    else
        set -gx STARSHIP_CONFIG $HOME/.config/starship.toml
        set -gx ATAC_THEME $HOME/.config/atac/tifa-ice-light.toml
        set -g fish_color_normal 17262e
        set -g fish_color_command 06677f
        set -g fish_color_keyword 06677f
        set -g fish_color_quote 006b56
        set -g fish_color_param 344c58
        set -g fish_color_option a34c70
        set -g fish_color_operator 06677f
        set -g fish_color_error b3264d
        set -g fish_color_valid_path --underline
        set -g fish_color_autosuggestion 657f8b
        set -g fish_color_search_match --background=c8eaf4
        set -g fish_color_selection --background=c8eaf4
        set -g fish_color_cancel b3264d
    end
end

__sync_dms_terminal_theme
function __sync_dms_terminal_default_colors
    if not test -t 1
        return
    end
    if test "$ATAC_THEME" = "$HOME/.config/atac/tifa-ice-light.toml"
        printf '\e]10;#17262E\a\e]11;#F6FBFD\a'
    else
        printf '\e]10;#e9e2d4\a\e]11;#16130b\a'
    end
end

# Keep prompt-time refresh as a fallback for shells opened outside Kitty.
function __sync_dms_terminal_theme_on_prompt --on-event fish_prompt
    __sync_dms_terminal_theme
    __sync_dms_terminal_default_colors
end

# Repaint idle prompts as soon as DMS writes the new palette.
function __sync_dms_terminal_theme_on_signal --on-signal USR1
    __sync_dms_terminal_theme
    __sync_dms_terminal_default_colors
    commandline -f repaint
end

if status is-interactive
    __sync_dms_terminal_default_colors
    if not set -q __dms_theme_watcher_pid; or not kill -0 $__dms_theme_watcher_pid 2>/dev/null
        command python3 $HOME/.local/bin/watch-dms-terminal-theme $fish_pid $HOME/.config/kitty/dank-theme.conf >/dev/null 2>&1 &
        set -g __dms_theme_watcher_pid $last_pid
        disown $__dms_theme_watcher_pid
    end
end

# Refresh the mode on launch and keep Atac's ANSI key labels legible in light mode.
function atac
    __sync_dms_terminal_theme
    __sync_dms_terminal_default_colors
    set -l kitty_theme $HOME/.config/kitty/dank-theme.conf
    if test -t 1; and test "$ATAC_THEME" = "$HOME/.config/atac/tifa-ice-light.toml"; and test -r $kitty_theme
        printf '\e]4;8;#344C58\a\e]4;15;#17262E\a'
    end
    set -l atac_binary (command -s atac)
    set -l text_color '#e9e2d4'
    if test "$ATAC_THEME" = "$HOME/.config/atac/tifa-ice-light.toml"
        set text_color '#17262E'
    end
    env -u NO_COLOR ATAC_THEME=$ATAC_THEME python3 $HOME/.local/bin/atac-color-relay $text_color $atac_binary $argv
    set -l atac_status $status
    __sync_dms_terminal_theme
    __sync_dms_terminal_default_colors
    if test -t 1; and test -r $kitty_theme
        for index in 8 15
            set -l original_color (string match -r --groups-only "^color$index"'[[:space:]]+(#[[:xdigit:]]{6})' <$kitty_theme)
            if test -n "$original_color"
                printf '\e]4;%s;%s\a' $index $original_color
            end
        end
    end
    return $atac_status
end

if status is-interactive
    set -l terminal_id (tty 2>/dev/null)
    if test -z "$terminal_id"
        set terminal_id $fish_pid
    end
    if test "$__DMS_FASTFETCH_TERMINAL" != "$terminal_id"
        fastfetch
        set -l quotes (cat $HOME/.config/fish/quotes.txt)
        if test (count $quotes) -gt 0
            set_color $fish_color_quote
            printf '  ✦ “%s” — Tifa Lockhart\n\n' $quotes[(random 1 (count $quotes))]
            set_color normal
        end
        set -gx __DMS_FASTFETCH_TERMINAL $terminal_id
    end
end
zoxide init fish | source
starship init fish | source
