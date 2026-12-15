{ lib, ... }:
{
  options.me.ports = lib.mkOption {
    type = lib.types.attrsOf lib.types.port;
    readOnly = true;
    description = "A registry of loopback ports used by each service";
  };

  config.me.ports = {
    # 10*** Infrastructure
    pihole = 10001;
    beszel_hub = 10002;
    beszel_agent = 10003;

    # 11*** Media
    navidrome = 11001;
    radarr = 11002;
    lidarr = 11003;
    prowlarr = 11004;
    aurral = 11005;

    # 12*** Compute and AI
    llama = 12001;

    # 14*** Communication
    signal_cli = 14001;
  };
}
