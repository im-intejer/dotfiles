{
  config,
  flake,
  lib,
  ...
}:
let
  mkService = import (flake.self + /lib/mkService.nix) lib;
  port = 8090;
in
mkService config
  {
    name = "beszel_hub";
    description = "Beszel dashboard";
    inherit port;
  }
  {

    services.beszel.hub = {
      enable = true;
      inherit port;
    };

  }
