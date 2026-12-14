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
    description = "Dashboardtool";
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
      addr = "127.0.0.1";
      port = port;
      domain = "grafana." + config.me.proxy.domain;
      settings = {
        security.secret_key = "$__file{${secret_key}}";

      };

    };
  }
