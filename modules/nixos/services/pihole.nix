{ config, lib, ... }:
let
  cfg = config.me.services.pihole;
  port = 8080;
in
{
  options.me.services.pihole.enable = lib.mkEnableOption "Pi-hole DNS filtering and web UI";

  config = lib.mkIf cfg.enable {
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

    me.proxy.services.pihole = port;
    me.proxy.upstreamConfig.pihole = "header_up Host {upstream_hostport}";

  };
}
