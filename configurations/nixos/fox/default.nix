# Apply this config with `just run` or `sudo nixos-rebuild switch --flake .#fox`

# Fox is a 2017 Macbook Air running NixOS.
# CPU: Intel i5-5350U @ 1.7Ghz
# 8 GB RAM | 512 GB SSD (256 GB dedicated to NixOS)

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

    pubkeys.ssh = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP8F0zWwhg4pmbR7m9NuiJIttD00J9QiSxJ8ps0/0W7u";

    users.upwrd.admin = true;

    # Feature switches
    desktop.enable = true; # niri + Noctalia + graphical login screen
    gaming.enable = true; # Steam
    services.tailscale.enable = true;

  };
}
