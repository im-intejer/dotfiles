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
    services.grafana = {
      enable = true;
      settings = {
        http_addr = "127.0.0.1";
        http_port = port;
        # enforce_domain = true;
        # root_url = "grafana." + config.me.proxy.domain;
        security = {
          inherit secret_key;
        };
      };

      # declarativePlugins = with pkgs.grafanaPlugins; [ ];

      # provision = {
      #   enable = true;
      #   dashboards.settings.providers = [
      #     {
      #       name = "default";
      #       disableDeletion = true;
      #       options.path = "/var/lib/grafana/dashboards";
      #     }
      #   ];

      # };

    };
  }
