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

NixOS hosts can still use the flake:

```bash
sudo nixos-rebuild switch --flake ~/Projects/dotfiles/flake#encom
```

## AI usage bar

Coding-enabled hosts install `ai-usagebar` for the
`felipeartur/ai-usagebar` Noctalia plugin. The bar replaces Claude Cockpit and
uses the `bar_2` widget. The package keeps upstream's own nixpkgs pin and its
test suite enabled.

## Encom T3 server

Encom runs a persistent `t3-serve` user service, independently of the desktop
app. User lingering starts it at boot without a graphical login; crashes are
restarted, and startup retries while Tailscale is unavailable. Suspend still
pauses the laptop and its services.

The backend binds only to `127.0.0.1:14312`. Tailscale Serve publishes
`https://encom.tailbe71e1.ts.net:9443`; port `8443` remains the existing
development route. Add `https://encom.tailbe71e1.ts.net:9443/mcp` as a
Streamable HTTP server in OpenMausBot, test it, and choose **Sign in**.

State lives in `~/.local/share/t3code-server`, separate from the desktop's
`~/.t3`; projects are under `~/Projects`. Existing provider credentials in
your home directory remain available to the service. Create a pairing code
for its approval page with:

```sh
t3-encom auth pairing create --base-dir ~/.local/share/t3code-server \
  --ttl 5m --label MausBot --base-url https://encom.tailbe71e1.ts.net:9443
```

Use `systemctl --user status t3-serve` or
`journalctl --user -u t3-serve` to inspect it. The headless release is pinned
separately in `flake/flake.nix` and `flake/flake.lock`; update the release URL
and `flake/packages/t3-server.nix` version together, then run
`nix flake update t3code-release` from `flake/`.
