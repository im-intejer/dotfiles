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
  token = config.sops.secrets."services/beszel/token".path;

in
mkService config
  {
    name = "beszel";
    description = "Beszel dashboard";
    inherit port;

    imports = [ flake.inputs.sops-nix.nixosModules.sops ];

  }
  {
    
    sops.secrets."services/beszel/token" = {
    };

    services.beszel.hub = {
      enable = true;
      inherit port;
    };

    services.beszel.agent = {
      enable = true;
      environment = {
        LISTEN = toString agent_port;
        HUB_URL = "http://127.0.0.1:${toString port}";
        KEY = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDzJR0NGbsflQxSo5o//GUJIHANTg+AMYqACSBPLiECx";
        TOKEN = token; 
      };

      smartmon.enable = true;

    };

  }
