# Settings specific to this one machine, an HP EliteDesk 800 G4 running headless.
# Reusable pieces live in /modules/nixos/ and the hardware scan lives in ./hardware-configuration.nix
# Options are documented in configuration.nix(5) and at https://search.nixos.org/options
{
  config,
  pkgs,
  flake,
  lib,
  ...
}:
let
  inherit (flake) inputs;
  admins = lib.attrNames (lib.filterAttrs (_: u: u.admin) config.me.users);
in
{
  imports = [
    ./hardware-configuration.nix
    inputs.sops-nix.nixosModules.sops
  ];

  networking = {
    hostName = "coyote";
    networkmanager = {
      enable = true;
      wifi.powersave = false;
    };
  };
  console.keyMap = "us";

  sops = {
    defaultSopsFile = ./secrets/secrets.yaml;
    defaultSopsFormat = "yaml";
    age.keyFile = config.users.users.${lib.head admins}.home + "/.config/sops/age/keys.txt";

    secrets."caddy/env" = {
      restartUnits = [ "caddy.service" ];
    };
  };

  services = {
    # The base Tailscale setup lives in /modules/nixos/services/tailscale.nix
    tailscale = {
      useRoutingFeatures = "server";
      extraSetFlags = [
        "--advertise-exit-node"
        "--accept-dns=false"
      ];
    };

    # Key only login. Tailscale traffic is already allowed through its trusted interface, so SSH works over the tailnet.
    openssh = {
      enable = true;
      openFirewall = false;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
        AllowUsers = admins;
        MaxAuthTries = 3;
        X11Forwarding = false;
        # Drop dead sessions after about three minutes instead of leaving them hanging.
        ClientAliveInterval = 60;
        ClientAliveCountMax = 3;
        PerSourcePenalties = "crash:3600s authfail:3600s max:86400s";
      };
    };

    caddy = {
      package = pkgs.caddy.withPlugins {
        plugins = [ "github.com/caddy-dns/porkbun@v0.3.1" ];
        hash = "sha256-YwOZ6e/k4kHk1b88MOejEr0Oa610ogeGPZc0QJxfek8";
      };
      environmentFile = config.sops.secrets."caddy/env".path;
      # Remove this line once everything works. Staging certificates are untrusted.
      # acmeCA = "https://acme-staging-v02.api.letsencrypt.org/directory";
    };
  };

  # Leave this at the release of the first install. Read `man configuration.nix` before changing it.
  system.stateVersion = "26.05";
}
