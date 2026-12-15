{
  config,
  flake,
  lib,
  ...
}:
let
  mkService = import (flake.self + /lib/mkService.nix) lib;
in
mkService config
  {
    name = "signal_cli";
    description = "Interface to send Signal messages";
  }

  (
    port: {
      virtualisation = {
        podman = {
          enable = true;
          dockerCompat = true;
          defaultNetwork.settings.dns_enabled = true;
        };

        oci-containers = {
          backend = "podman";
          containers.signal-api = {
            image = "ghcr.io/asamk/signal-cli:0.14.11-native";
            autoStart = true;

            # Bind to 127.0.0.1 so only local services can access your Signal API
            ports = [ "127.0.0.1:${toString port}:${toString port}" ];

            # Persist cryptographic keys, device links, and account data
            volumes = [
              "/var/lib/signal-cli:/home/.local/share/signal-cli"
            ];

            environment = {
              # Modes: "normal" (HTTP REST), "native" (faster, lower RAM), or "json-rpc"
              MODE = "native";
            };
          };
        };
      };

      # Ensure the host storage directory exists with safe permissions before the container starts
      systemd.tmpfiles.rules = [
        "d /var/lib/signal-cli 0750 root root -"
      ];

    }
  )
