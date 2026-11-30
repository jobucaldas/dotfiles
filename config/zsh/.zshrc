# The system supplies Oh My Zsh framework, stock plugins, and stock theme
# (NixOS profile, Arch packages, or ~/.oh-my-zsh).
for dir in /run/current-system/sw/share/oh-my-zsh /usr/share/oh-my-zsh "$HOME/.oh-my-zsh"; do
  [ -r "$dir/oh-my-zsh.sh" ] && export ZSH="$dir" && break
done
unset dir
export ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"
export ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/oh-my-zsh"

plugins=(git kitty kubectl opentofu ssh)
ZSH_THEME=nanotech

[ -r "$ZSH/oh-my-zsh.sh" ] && source "$ZSH/oh-my-zsh.sh"

# History options should be set after Oh My Zsh sourcing.
HISTSIZE="10000"
SAVEHIST="10000"
HISTFILE="$HOME/.zsh_history"
mkdir -p "$(dirname "$HISTFILE")"

set_opts=(
  HIST_FCNTL_LOCK HIST_IGNORE_DUPS HIST_IGNORE_SPACE SHARE_HISTORY
  NO_APPEND_HISTORY NO_EXTENDED_HISTORY NO_HIST_EXPIRE_DUPS_FIRST
  NO_HIST_FIND_NO_DUPS NO_HIST_IGNORE_ALL_DUPS NO_HIST_SAVE_NO_DUPS
)
for opt in "${set_opts[@]}"; do
  setopt "$opt"
done
unset opt set_opts

for f in /run/current-system/sw/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh; do
  if [ -r "$f" ]; then
    source "$f"
    ZSH_AUTOSUGGEST_STRATEGY=(history)
    break
  fi
done

for f in /run/current-system/sw/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
  if [ -r "$f" ]; then
    source "$f"
    ZSH_HIGHLIGHT_HIGHLIGHTERS=(main)
    break
  fi
done
unset f

export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

# Load the BWS token only for BWS and SecretSpec commands
function bws() (
  if [[ -z "${BWS_ACCESS_TOKEN:-}" && -r "$HOME/.config/bws/laptop.token" ]]; then
    export BWS_ACCESS_TOKEN="$(< "$HOME/.config/bws/laptop.token")"
  fi
  command bws "$@"
)
function secretspec() (
  if [[ -z "${BWS_ACCESS_TOKEN:-}" && -r "$HOME/.config/bws/laptop.token" ]]; then
    export BWS_ACCESS_TOKEN="$(< "$HOME/.config/bws/laptop.token")"
  fi
  command secretspec "$@"
)

(( $+commands[pfetch] )) && pfetch
