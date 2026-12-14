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
    name = "Prometheus";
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

    };
  }
