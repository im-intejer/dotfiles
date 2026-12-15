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
    name = "pihole";
    description = "Pi-hole DNS filtering and web UI";
    # inherit port;
    upstream = "header_up Host {upstream_hostport}";
  }

  (
    port: {
      services.pihole-ftl = {
        enable = true;

        # Uncomment when I have my own router
        #
        # # DNS cannot go through a reverse proxy, so clients need port 53 open.
        # openFirewallDNS = true;
        settings.dns = {
          upstreams = [
            "1.1.1.1"
            "9.9.9.9"
          ];
          listeningMode = "ALL";
          rateLimit = {
            count = 20000;
            interval = 60;
          };
        };
        lists = [
          { url = "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts"; }
        ];
      };

      # Loopback only. Caddy is the way in.
      services.pihole-web = {
        enable = true;
        ports = [ "127.0.0.1:${toString port}" ];
      };

    }
  )
