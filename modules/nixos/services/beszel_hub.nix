{
  config,
  flake,
  lib,
  ...
}:
let
  mkService = import (flake.self + /lib/mkService.nix) lib;
in
mkService config
  {
    name = "beszel_hub";
    description = "Beszel dashboard";
    domain_name = "beszel";
  }
  (port: {
    services.beszel.hub = {
      enable = true;
      inherit port;
    };

  })
