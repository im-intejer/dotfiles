{
  config,
  flake,
  lib,
  ...
}:
let
  mkService = import (flake.self + /lib/mkService.nix) lib;
  port = 9001;
  systemd_export_port = 9002;
in
mkService config
  {
    name = "prometheus";
    description = "Service data aggregator";
    inherit port;
  }
  {
    services.prometheus = {
      enable = true;
      inherit port;
      exporters = {
        node = {
          enable = true;
          enabledCollectors = [ "systemd" ];
          port = systemd_export_port;
        };
      };

      scrapeConfigs = [
        {
          job_name = "chrysalis";
          static_configs = [
            {
              targets = [ "127.0.0.1:${toString config.services.prometheus.exporters.node.port}" ];
            }
          ];
        }
      ];

    };
  }
