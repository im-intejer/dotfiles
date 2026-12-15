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
    description = "Signal REST API for sending notifications";
    # The API has no authentication, so keep it off the Caddy proxy.
    proxy = false;
  }
  (port: {
    virtualisation = {
      podman = {
        enable = true;
        dockerCompat = true;
      };

      users.groups.signalc = { };

      users.users.signalc = {
        group = "signalc";
        isSystemUser = true;
        linger = true;
        # Podman stores everything in the user's home
        home = "/var/lib/signalc";
        createHome = true;
        # needs to be enabled before Podman's first run as the user
        autoSubUidGidRange = true;
      };

      oci-containers = {
        backend = "podman";
        containers.signalc = {
          podman.user = "signalc"; # run Podman under the service user
          user = "signalc";
          extraOptions = [
            "--userns=keep-id"
          ];

          # Pin this to a specific release tag once you have it working.
          image = "docker.io/bbernhard/signal-cli-rest-api:latest";
          autoStart = true;

          # Loopback only, so just services on this machine can send messages as you.
          ports = [ "127.0.0.1:${toString port}:${toString port}" ];

          volumes = [
            "/var/lib/signal-cli:/home/.local/share/signal-cli"
          ];

          environment = {
            MODE = "native";
            PORT = toString port;
          }; # No aardvark-dns on this machine, since Pi-hole owns port 53.
          extraOptions = [ "--dns=1.1.1.1" ];

        };
      };
    };

    systemd.tmpfiles.rules = [
      "d /var/lib/signal-cli 0750 1000 1000 -"
    ];
  })
