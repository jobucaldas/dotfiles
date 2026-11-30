#!/usr/bin/env bash
# Symlink chosen config packages from ./config into a target directory with GNU stow.
#
# Usage:
#   ./install.sh                  pick packages from a menu
#   ./install.sh mango niri       install these packages
#   ./install.sh -a               install every package
#   ./install.sh -n kitty         dry run, change nothing
#   ./install.sh -t DIR kitty     target DIR instead of $HOME
#   ./install.sh -D kitty         remove the links again
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/config"
target="$HOME"
all=0 dry=() action=-R

while getopts "ant:Dh" opt; do
  case $opt in
    a) all=1 ;;
    n) dry=(-n) ;;
    t) target="$OPTARG" ;;
    D) action=-D ;;
    *) sed -n '2,10p' "${BASH_SOURCE[0]}"; exit 0 ;;
  esac
done
shift $((OPTIND - 1))

command -v stow >/dev/null || { echo "stow is not installed" >&2; exit 1; }

mapfile -t pkgs < <(find "$root" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)

if ((all)); then
  chosen=("${pkgs[@]}")
elif (($#)); then
  chosen=("$@")
else
  echo "Packages:"
  for i in "${!pkgs[@]}"; do printf '  %2d) %s\n' "$((i + 1))" "${pkgs[i]}"; done
  read -rp "Numbers or names, space separated (a = all): " -a picks
  chosen=()
  for p in "${picks[@]}"; do
    if [[ $p == a ]]; then chosen=("${pkgs[@]}"); break
    elif [[ $p =~ ^[0-9]+$ && $p -ge 1 && $p -le ${#pkgs[@]} ]]; then chosen+=("${pkgs[p-1]}")
    else chosen+=("$p"); fi
  done
fi

((${#chosen[@]})) || { echo "nothing selected" >&2; exit 1; }
mkdir -p "$target"

fail=0
for p in "${chosen[@]}"; do
  if [[ ! -d $root/$p ]]; then echo "skip $p: no such package" >&2; fail=1; continue; fi
  if stow "${dry[@]}" --no-folding -v "$action" -d "$root" -t "$target" "$p"; then
    echo "ok   $p"
  else
    echo "FAIL $p (existing files in the way? move them or use -t)" >&2; fail=1
  fi
done
exit $fail
