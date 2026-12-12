# Entry point for every NixOS machine (host files import this as `self.nixosModules.default`).
# For per-user settings see /modules/home/*.
#
# The modules below do nothing until their switch is turned on in the host file
#   me.desktop.enable  (desktop.nix)  niri + Noctalia + login screen
#   me.gaming.enable   (gaming.nix)   Steam
#   me.server.enable   (server.nix)   headless self-recovery defaults
#   me.services.*      (services/)    one switch per service, see services/default.nix
#   me.proxy.enable    (services/proxy.nix)  Caddy with one subdomain per service
{ flake, lib, ... }:
let
  autoload = import (flake.inputs.self + /lib/autoload.nix);
in
{
  imports = [ ../common ] ++ (autoload lib ./.);
}
