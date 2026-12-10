# Apply this config with `just run` or `sudo nixos-rebuild switch --flake .#coyote`

# Coyote is an HP EliteDesk 800 G4 running NixOS.

{ flake, ... }:
let
  inherit (flake) inputs;
  inherit (inputs) self;
in
{
  imports = [
    self.nixosModules.default
    ./configuration.nix
  ];

  me = {
    # Users on this machine. Each one needs configurations/home/<name>.nix
    users.upwrd = {
      admin = true;
      extraGroups = [
        "samba"
        "media"
      ];
      shell = "zsh";
      sshKeys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP8F0zWwhg4pmbR7m9NuiJIttD00J9QiSxJ8ps0/0W7u upwrd@fox"
      ];
    };

    # Feature switches
    desktop.enable = false; # niri + Noctalia + graphical login screen
    gaming.enable = false; # Steam
    server.enable = true; # watchdog, no sleep, GC, SMART

    # Services, defined in /modules/nixos/services/
    services = {
      tailscale.enable = true;
      pihole.enable = true;
      llama.enable = true;
      samba.enable = true;
      navidrome.enable = true;
    };

    # Every service above that has a web UI gets <name>.home.intejer.dev through Caddy.
    proxy = {
      enable = true;
      domain = "home.intejer.dev";

      # Found via tailscale ip -4
      address = "100.92.245.95";
      acme.dns = ''
        porkbun {
          api_key {env.PORKBUN_API_KEY}
          api_secret_key {env.PORKBUN_API_SECRET_KEY}
        }
      '';
    };
  };
}
