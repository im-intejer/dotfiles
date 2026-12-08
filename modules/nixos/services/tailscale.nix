{ config, lib, ... }:
let
  cfg = config.me.services.tailscale;
in
{
  options.me.services.tailscale.enable = lib.mkEnableOption "Tailscale with an nftables firewall";

  config = lib.mkIf cfg.enable {
    services.tailscale = {
      enable = true;
      # extraSetFlags = [ "--accept-dns=false" ];
    };

    networking = {
      nftables.enable = true;
      firewall = {
        enable = true;
        trustedInterfaces = [ config.services.tailscale.interfaceName ];
        allowedUDPPorts = [ config.services.tailscale.port ];
      };
    };

    systemd = {
      services.tailscaled.serviceConfig.Environment = [ "TS_DEBUG_FIREWALL_MODE=nftables" ];
      network.wait-online.enable = false;
    };

    boot.initrd.systemd.network.wait-online.enable = false;
  };
}
