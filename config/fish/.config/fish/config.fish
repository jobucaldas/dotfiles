# Fish counterpart of config/zsh. Fish stays the login shell.

# Keep the distro defaults when present
if test -r /usr/share/cachyos-fish-config/cachyos-config.fish
    source /usr/share/cachyos-fish-config/cachyos-config.fish
end

fish_add_path -g $HOME/.local/bin $HOME/.cargo/bin

set -gx XCURSOR_THEME Remus-White
set -gx XCURSOR_SIZE 30
set -gx EDITOR nvim
set -gx BROWSER helium
set -gx TERMINAL kitty

alias ll 'ls -l'
alias spcli spotify_player
alias gearlever 'flatpak run it.mijorus.gearlever'

# yazi: cd into the directory it exits in
function y
    set tmp (mktemp -t "yazi-cwd.XXXXX")
    command yazi $argv --cwd-file="$tmp"
    set cwd (cat -- "$tmp")
    if test -n "$cwd" -a "$cwd" != "$PWD"
        builtin cd -- "$cwd"
    end
    rm -f -- "$tmp"
end

# Load the BWS token only for BWS and SecretSpec commands
function bws
    if test -z "$BWS_ACCESS_TOKEN" -a -r $HOME/.config/bws/laptop.token
        set -lx BWS_ACCESS_TOKEN (cat $HOME/.config/bws/laptop.token)
    end
    command bws $argv
end

function secretspec
    if test -z "$BWS_ACCESS_TOKEN" -a -r $HOME/.config/bws/laptop.token
        set -lx BWS_ACCESS_TOKEN (cat $HOME/.config/bws/laptop.token)
    end
    command secretspec $argv
end

if status is-interactive; and command -q pfetch
    pfetch
end
