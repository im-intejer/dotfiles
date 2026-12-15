{
  config,
  flake,
  lib,
  ...
}:
let
  mkService = import (flake.self + /lib/mkService.nix) lib;
  token = config.sops.secrets."services/beszel/token".path;

in
mkService config
  {
    name = "beszel_agent";
    description = "Beszel data collection";
    imports = [ flake.inputs.sops-nix.nixosModules.sops ];
  }
  (port: {

    sops.secrets."services/beszel/token" = { };

    services.beszel.agent = {
      enable = true;
      environment = {
        LISTEN = toString port;
        HUB_URL ="https://beszel.${config.me.proxy.domain}";
        KEY = config.me.pubkeys.ssh;
        TOKEN_FILE = token;
      };

      smartmon.enable = true;

    };

  })
