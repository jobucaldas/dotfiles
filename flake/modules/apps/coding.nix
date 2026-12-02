{
  config,
  pkgs,
  lib,
  ...
}:

{
  imports = [
    ./ai.nix
  ];

  config = lib.mkIf config.features.coding.enable {
    virtualisation.containers.policy = {
      default = [
        { type = "insecureAcceptAnything"; }
      ];
    };

    virtualisation.podman = {
      enable = true;

      # Create a "docker" alias so you can still type "docker run ..."
      dockerCompat = true;

      # DNS name resolution for containers
      defaultNetwork.settings.dns_enabled = true;
    };

    environment.systemPackages = with pkgs; [
      ## CLI
      bws
      herdr
      secretspec
      sops
      age
      awscli
      kubectl
      ansible
      opentofu
      podman-compose
      pre-commit

      ## Sec
      trivy

      ## Linters
      statix
      tflint
      hadolint
      actionlint
      kube-linter

      ## Apps
      zed-editor

      ## Languages
      go
      gcc
      bun
      cargo
      rustup
      nodejs
      python3

      # Nix
      nil
      nixfmt
    ];
  };
}
