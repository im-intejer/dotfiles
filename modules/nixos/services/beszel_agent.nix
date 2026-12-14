{
  config,
  flake,
  lib,
  ...
}:
let
  mkService = import (flake.self + /lib/mkService.nix) lib;
  port = 45876;
  token = config.sops.secrets."services/beszel/token".path;

in
mkService config
  {
    name = "beszel_agent";
    description = "Beszel data collection";
    inherit port;
    domain_name = "beszel";
    imports = [ flake.inputs.sops-nix.nixosModules.sops ];

  }
  {

    sops.secrets."services/beszel/token" = { };

    services.beszel.agent = {
      enable = true;
      environment = {
        LISTEN = toString port;
        HUB_URL = "beszel" + config.me.proxy.domain; #"http://127.0.0.1:${toString port}";
        KEY = config.me.pubkeys.ssh;
        TOKEN = token;
      };

      smartmon.enable = true;

    };

  }
