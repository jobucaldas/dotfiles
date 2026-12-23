{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:
{
  imports = [
    inputs.nixrepo.nixosModules.default

    ./bootloader.nix
    ./secrets.nix
    ../users/deploy/user.nix

    ./apps/general.nix
    ./apps/github.nix
    ./apps/coding.nix
    ./apps/gaming.nix
    ./apps/waydroid.nix
  ];

  # Feature Flags
  options.features = {
    # Choose the default desktop
    defaultDesktop = lib.mkOption {
      type = lib.types.enum [
        "mango"
        "niri"
        "gnome"
      ];
      default = "mango";

      description = "Desktop environment/window manager";
    };

    # Enable coding stuff
    coding.enable = lib.mkEnableOption "coding apps and tools";

    # Enable secure boot
    secureboot.enable = lib.mkEnableOption "secure boot";
  };

  config = {
    nixpkgs = {
      overlays = [
        inputs.nixrepo.overlays.default

        # nixpkgs d4f25a3 regressions that fail to build (and are not cached):
        # bws links -lsqlite3 without declaring it, and deadlock-mod-manager
        # forces a system AWS-LC that is not available.
        (final: prev: {
          bws = prev.bws.overrideAttrs (old: {
            buildInputs = (old.buildInputs or [ ]) ++ [ final.sqlite ];
          });
          deadlock-mod-manager = prev.deadlock-mod-manager.overrideAttrs (old: {
            preBuild = (old.preBuild or "") + "\nunset AWS_LC_SYS_USE_SYSTEM\n";
          });
          # hadolint 2.15.1 does not configure on GHC 9.12: spdx wants
          # Cabal-syntax <3.17 and language-docker wants time <1.14. Hydra
          # has no build, so take the upstream static binary of the same version.
          hadolint = prev.stdenvNoCC.mkDerivation {
            pname = "hadolint";
            version = "2.15.1";
            src = prev.fetchurl {
              url = "https://github.com/hadolint/hadolint/releases/download/v2.15.1/hadolint-linux-x86_64";
              hash = "sha256-xxh9uU7u7KlWUZpq8XGtwxRTlBoed3lh9uaA9pfIxQc=";
            };
            dontUnpack = true;
            installPhase = ''
              runHook preInstall
              install -Dm755 $src $out/bin/hadolint
              runHook postInstall
            '';
            meta = prev.hadolint.meta // {
              platforms = [ "x86_64-linux" ];
            };
          };
        })
      ];

      # Allow unfree packages
      config.allowUnfree = true;
    };

    nix = {
      settings = {
        # `substituters` replaces Nix's defaults, so cache.nixos.org has to be
        # listed or a miss is compiled on the machine. nyx serves the CachyOS
        # kernel. The extra keys are the upstream caches jobucaldas proxies.
        substituters = [
          "https://cache.nixos.org/"
          "https://jobucaldas.cachix.org/"
          "https://cache.numtide.com"
          "https://nyx-cache.chaotic.cx/"
        ];

        trusted-public-keys = [
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
          "jobucaldas.cachix.org-1:4o9hp3maBYH6XQttsIg9KKHOGdvfa5YkUNQzbzXH3nU="
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
          "jovian.cachix.org-1:8Vq4Txku6VZIRhYrHYki3Ab9XHJRoWmdYqMqj4rB/Uc="
          "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
          "jovian-nixos.cachix.org-1:mAWLjAxLNlfxAnozUjOqGj4AxQwCl7MXwOfu7msVlAo="
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
          "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
          "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk="
        ];

        trusted-users = [
          "deploy"
        ];

        experimental-features = [
          "nix-command"
          "flakes"
        ];

        auto-optimise-store = true;
      };

      gc = {
        automatic = true;
        dates = "daily";
        options = "--delete-older-than 10d";
      };
    };

    hardware = {
      # Enable OpenGL/Vulkan
      graphics = {
        enable = true;
        enable32Bit = true; # Crucial for running 32-bit games (like Wine/Proton)
      };

      bluetooth = {
        enable = true;
        powerOnBoot = true;

        settings = {
          General = {
            Experimental = true;
            Enable = "Source,Sink,Media,Socket";
          };
        };
      };

      xone.enable = true;
    };

    powerManagement = {
      enable = true;
      powertop.enable = true;
    };

    swapDevices = [
      {
        device = "/var/lib/swapfile";
        size = 16 * 1024;
      }
    ];
    zramSwap.enable = true;

    xdg.portal.enable = true;

    networking = {
      wireless.enable = true; # Enables wireless support via wpa_supplicant.

      networkmanager.enable = true;

      # Configure network proxy if necessary
      # proxy.default = "http://user:password@proxy:port/";
      # proxy.noProxy = "127.0.0.1,localhost,internal.domain";

      firewall = {
        # Open ports in the firewall.
        allowedTCPPorts = [ 57621 ]; # Spotifyd port
        allowedUDPPorts = [ 5353 ]; # Spotifyd port

        # Or disable the firewall altogether.
        # enable = false;
      };
    };

    security = {
      polkit.enable = true;
      rtkit.enable = true;

      pam.services = {
        swaylock = { };
        login.enableGnomeKeyring = true;
      };
    };

    # Set your time zone.
    time.timeZone = "America/Sao_Paulo";

    fonts = {
      packages = with pkgs; [
        dejavu_fonts
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-cjk-serif
        noto-fonts-color-emoji
        noto-fonts-monochrome-emoji
        fira-code
        fira-code-symbols
        font-awesome
        monaspace
        # jetbrains-mono
      ];

      fontDir.enable = true;
    };

    environment = {
      pathsToLink = [
        "/share/oh-my-zsh"
        "/share/zsh"
        "/share/zsh-syntax-highlighting"
      ];

      systemPackages = with pkgs; [
        ## System Utilities
        udiskie
        git
        zsh
        oh-my-zsh
        zsh-autosuggestions
        zsh-syntax-highlighting
        tmux
        nixfmt
        nil
        wget
        sbctl
        ffmpeg
        jq
        curl
        p7zip
        fuzzel
        zenity
        htop
        ripgrep
        nerd-fonts.fira-code

        ## CLI
        git
        mpv
        stow
        wiremix
        jfbview
        swayimg
        unzip
        rclone
        rsync
        pfetch-rs
        imagemagick
        spotify-player
        findutils
        python3

        ## Apps
        kitty
        kitty.terminfo

        ## Desktop
        mako
        quickshell
        swaylock
        swayidle
        xwayland-satellite
        libsForQt5.qt5ct
        kdePackages.qt6ct
        kdePackages.qtstyleplugin-kvantum
        kdePackages.breeze

        ## Theme sync: gsettings/dconf are required by Noctalia's GTK template
        ## to set color-scheme/gtk-theme (libadwaita dark mode + GTK3 apps)
        glib
        dconf
      ];

      etc."xdg/quickshell/shell.qml".text = ''
        import Quickshell

        ShellRoot {}
      '';
    };

    # Setup applications
    programs = {
      # Workaround to run apps that look for libraries directly
      nix-ld = {
        enable = true;
        libraries = with pkgs; [
          # Libraries needed for Fields of Mistria mod loader
          icu
          libice
          libsm
          libx11
          libxcursor
          libxext
          libxfixes
          libxi
          libxrandr
          libxrender
          libxtst
          libxkbcommon

          # Font stuff
          fontconfig
          freetype
        ];
      };

      neovim = {
        enable = true;
        defaultEditor = true;
        viAlias = true;
        vimAlias = true;
      };

      zsh.enable = true;

      tmux = {
        enable = true;

        keyMode = "vi";

        plugins = with pkgs.tmuxPlugins; [
          cpu
          resurrect
          continuum
          yank
          battery
          better-mouse-mode
          tokyo-night-tmux
        ];

        extraConfig = "
          set -g mouse on
          set -g xterm-keys on
          set -s extended-keys on
          set -s extended-keys-format csi-u
          set -as terminal-features ',xterm*:extkeys,tmux*:extkeys,screen*:extkeys'
          set -sg escape-time 10
        ";
      };
      appimage = {
        enable = true;
        binfmt = true;
      };

      # Some programs need SUID wrappers, can be configured further or are
      # started in user sessions.
      # mtr.enable = true;
      # gnupg.agent = {
      #   enable = true;
      #   enableSSHSupport = true;
      # };
    };

    services = {
      xserver = {
        videoDrivers = [ "amdgpu" ];

        # Enable the X11 windowing system.
        enable = true;
        exportConfiguration = true;

        # Remove xterm
        desktopManager.xterm.enable = false;
        excludePackages = [ pkgs.xterm ];

        # Enable touchpad support (enabled default in most desktopManager).
        # libinput.enable = true;
      };

      upower.enable = true;

      # Enable CUPS to print documents.
      printing.enable = true;

      # Enable sound with pipewire.
      pulseaudio = {
        enable = false;
      };
      pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
        # If you want to use JACK applications, uncomment this
        #jack.enable = true;

        # use the example session manager (no others are packaged yet so this is enabled by default,
        # no need to redefine it in your config for now)
        #media-session.enable = true;

        wireplumber = {
          enable = true;
        };
      };

      udisks2.enable = true;
      gvfs.enable = true;

      envfs = {
        enable = true;

        extraFallbackPathCommands = ''
          ln -s ${pkgs.systemd}/bin/systemctl $out/systemctl
          ln -s ${pkgs.python3}/bin/python3 $out/python3
        '';
      };

      tailscale = {
        enable = true;
        useRoutingFeatures = "both";
        extraSetFlags = [
          "--ssh"
        ];
      };

      spotifyd = {
        enable = true;
      };

      # Enable the OpenSSH daemon.
      openssh = {
        enable = true;

        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          PermitRootLogin = "no";
        };
      };
    };

    systemd = {
      # Deploys reach hosts over Tailscale SSH, which is a child of tailscaled.
      # Restarting it during activation kills the deploy's own connection and
      # triggers a rollback, so apply new versions on the next boot instead.
      services.tailscaled.restartIfChanged = false;

      # Prefer directly connected local routes (e.g. home LAN) over Tailscale
      # subnet routes in table 52 (priority 5270) when accept-routes is enabled.
      # Prefix length 0 (default route) is suppressed so Tailscale peers,
      # remote subnet routes, and exit nodes still match table 52.
      services.tailscale-prefer-local-lan = {
        description = "Prefer directly connected local routes over Tailscale subnet routes";
        after = [
          "network-online.target"
          "tailscaled.service"
        ];
        wants = [ "network-online.target" ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          for fam in -4 -6; do
            if ! ${pkgs.iproute2}/bin/ip "$fam" rule show priority 5260 | ${pkgs.gnugrep}/bin/grep -q 'suppress_prefixlength 0'; then
              ${pkgs.iproute2}/bin/ip "$fam" rule add pref 5260 lookup main suppress_prefixlength 0
            fi
          done
        '';
        preStop = ''
          for fam in -4 -6; do
            ${pkgs.iproute2}/bin/ip "$fam" rule delete pref 5260 lookup main suppress_prefixlength 0 2>/dev/null || true
          done
        '';
      };

      user.services.udiskie = {
        description = "udiskie automounter";
        wantedBy = [ "graphical-session.target" ];
        after = [ "graphical-session.target" ];

        serviceConfig = {
          ExecStart = "${pkgs.udiskie}/bin/udiskie --automount";
          Restart = "on-failure";
        };
      };

      # Keep NixOS service behavior; use config linked by Home Manager from repo.
      services.spotifyd.serviceConfig.ExecStart = lib.mkForce "${pkgs.spotifyd}/bin/spotifyd --no-daemon --cache-path /var/cache/spotifyd --config-path /home/jobu/.config/spotifyd/spotifyd.conf";

      # Needed for swap to be treated correctly
      oomd.enable = true;
    };

    system = {
      autoUpgrade = {
        enable = true;
        dates = "weekly";
      };

      # This value determines the NixOS release from which the default
      # settings for stateful data, like file locations and database versions
      # on your system were taken. It‘s perfectly fine and recommended to leave
      # this value at the release version of the first install of this system.
      # Before changing this value read the documentation for this option
      # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
      stateVersion = "26.05"; # Did you read the comment?
    };
  };
}
