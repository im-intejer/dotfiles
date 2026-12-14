{
  config,
  flake,
  lib,
  ...
}:
let
  mkService = import (flake.self + /lib/mkService.nix) lib;
  port = 3000;
  secret_key = config.sops.secrets."services/grafana/secret_key".path;
in
mkService config
  {
    name = "grafana";
    description = "Dashboarding tool";
    inherit port;

    imports = [ flake.inputs.sops-nix.nixosModules.sops ];
  }
  {
    sops.secrets."services/grafana/secret_key" = {
      owner = "grafana";
      restartUnits = [ "grafana.service" ];
    };

    services.grafana = {
      enable = true;
      settings = {
        http_addr = "127.0.0.1";
        http_port = port;
        security.secret_key = "$__file{${secret_key}}";

      };

    };
  }
