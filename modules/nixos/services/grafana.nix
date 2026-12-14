{
  config,
  flake,
  lib,
  ...
}:
let
  mkService = import (flake.self + /lib/mkService.nix) lib;
  port = 3000;
in
mkService config
  {
    name = "grafana";
    description = "Dashboarding tool";
    inherit port;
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
          secret_key = config.sops.secrets."grafana/secret_key".path;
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
