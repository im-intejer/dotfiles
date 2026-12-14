{
  config,
  flake,
  lib,
  ...
}:
let
  mkService = import (flake.self + /lib/mkService.nix) lib;
  port = 8090;
  agent_port = 45876;
in
mkService config
  {
    name = "beszel";
    description = "Beszel dashboard";
    inherit port;
  }
  {
    services.beszel.hub = {
      enable = true;
      inherit port;
    };

    # services.beszel.agent = {
    #   enable = true;
      
    }

  }
