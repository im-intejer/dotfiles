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

  # Users on this machine. Each one needs configurations/home/<name>.nix
  myusers = [ "upwrd" ];

  me = {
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
      media.enable = true;
    };

    # Every service above that has a web UI gets <name>.home.arpa through Caddy.
    proxy = {
      enable = true;
      domain = "home.arpa";
      # Coyote's LAN address. Pi-hole answers every name under the domain with it.
      # Found via tailscale ip -4
      address = "100.92.245.95";
    };
  };
}
