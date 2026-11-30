# Dotfiles

Personal dotfiles for my machines, more so a backup for me and a base for people who want to do the same.

## Installation

Configs live in `config/<package>/` and are symlinked into `$HOME` with
[GNU stow](https://www.gnu.org/software/stow/). Pick what you want:

```bash
git clone -b stow https://github.com/jobucaldas/dotfiles.git
cd dotfiles
./install.sh                # menu
./install.sh mango niri     # named packages
./install.sh -a             # everything
./install.sh -n kitty       # dry run
./install.sh -D kitty       # remove links
```

Existing files in the way make stow abort for that package; move them first or
try a scratch location with `-t DIR`.

The window managers (`mango`, `niri`, `hyprland`) all use a scrolling layout and
the same keybinds, with Noctalia as the shell. `hyprland` targets 0.57+ (Lua config).
